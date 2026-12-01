// SPDX-License-Identifier: MIT
pragma solidity ^0.8.29;

import { Test } from "forge-std/Test.sol";
import { IReactive } from "@reactive/src/interfaces/IReactive.sol";
import { IPayable } from "@reactive/src/interfaces/IPayable.sol";
import { TickFeed } from "../src/TickFeed.sol";
import { TickThen } from "../src/TickThen.sol";
import { StopDesk } from "../src/StopDesk.sol";
import { MockSystem } from "./MockSystem.sol";
import { MockProxy } from "./MockProxy.sol";

contract TickThenTest is Test {
    address constant SYSTEM = 0x8888888888888888888888888888888888888888;
    uint256 constant ORIGIN = 84532;
    uint256 constant DEST = 84532;
    uint256 constant THRESHOLD = 1680_00000000; // $1,680.00 with 8 decimals
    uint256 constant TICK_TOPIC0 = uint256(keccak256("Tick(address,uint256,uint256)"));

    TickFeed feed;
    MockProxy proxy;
    TickThen stop;
    StopDesk desk;

    function setUp() public {
        MockSystem sys = new MockSystem();
        vm.etch(SYSTEM, address(sys).code);
        vm.deal(SYSTEM, 10 ether);

        feed = new TickFeed();
        proxy = new MockProxy();
        vm.deal(address(proxy), 1 ether);

        stop = new TickThen{value: 1 ether}(ORIGIN, address(feed), THRESHOLD, false, DEST);
        desk = new StopDesk{value: 1 ether}(IPayable(payable(address(proxy))), address(stop));
        stop.setRecipient(address(desk));
    }

    function _record(uint256 price, address poster, address origin)
        internal
        view
        returns (IReactive.LogRecord memory rec)
    {
        rec.chainId = ORIGIN;
        rec.contractAddress = origin;
        rec.topic0 = TICK_TOPIC0;
        rec.topic1 = uint256(uint160(poster));
        rec.data = abi.encode(price, block.timestamp);
        rec.blockNumber = block.number;
    }

    function _react(uint256 price) internal {
        vm.prank(SYSTEM);
        stop.react(_record(price, address(this), address(feed)));
    }

    function test_below_threshold_does_not_callback() public {
        _react(1700_00000000);
        assertFalse(stop.fired());
        assertEq(MockSystem(payable(SYSTEM)).callbackCount(), 0);
    }

    function test_cross_below_requests_callback_once() public {
        _react(1650_00000000);
        assertTrue(stop.fired());
        assertEq(MockSystem(payable(SYSTEM)).callbackCount(), 1);
        assertEq(MockSystem(payable(SYSTEM)).lastRecipient(), address(desk));

        _react(1600_00000000);
        assertEq(MockSystem(payable(SYSTEM)).callbackCount(), 1);
    }

    function test_exact_threshold_fires_for_below_stop() public {
        _react(THRESHOLD);
        assertTrue(stop.fired());
    }

    function test_above_stop_fires_on_or_above() public {
        TickThen up = new TickThen{value: 1 ether}(ORIGIN, address(feed), THRESHOLD, true, DEST);
        StopDesk desk2 = new StopDesk{value: 1 ether}(IPayable(payable(address(proxy))), address(up));
        up.setRecipient(address(desk2));

        IReactive.LogRecord memory rec = _record(1670_00000000, address(this), address(feed));
        vm.prank(SYSTEM);
        up.react(rec);
        assertFalse(up.fired());

        rec = _record(1680_00000000, address(this), address(feed));
        vm.prank(SYSTEM);
        up.react(rec);
        assertTrue(up.fired());
    }

    function test_proxy_delivers_and_desk_records() public {
        _react(1650_00000000);
        bytes memory payload = MockSystem(payable(SYSTEM)).lastPayload();
        proxy.deliver(address(desk), address(stop), payload);
        assertEq(desk.fireCount(), 1);
        assertEq(desk.lastPrice(), 1650_00000000);
        assertEq(desk.lastThreshold(), THRESHOLD);
        assertFalse(desk.lastAbove());
    }

    function test_unauthorized_direct_call_reverts() public {
        vm.expectRevert();
        desk.fired(address(stop), 1, THRESHOLD, false);
    }

    function test_wrong_sender_injected_reverts() public {
        _react(1650_00000000);
        bytes memory payload = MockSystem(payable(SYSTEM)).lastPayload();
        vm.expectRevert();
        proxy.deliver(address(desk), address(0xBEEF), payload);
    }

    function test_wrong_feed_is_ignored() public {
        vm.prank(SYSTEM);
        stop.react(_record(1600_00000000, address(this), address(0x1234)));
        assertFalse(stop.fired());
        assertEq(MockSystem(payable(SYSTEM)).callbackCount(), 0);
    }

    function test_non_system_cannot_react() public {
        vm.expectRevert();
        stop.react(_record(1600_00000000, address(this), address(feed)));
    }

    function test_subscribe_called_on_construct() public {
        assertEq(MockSystem(payable(SYSTEM)).subscribeCount(), 1);
    }

    function test_no_recipient_does_not_mark_fired() public {
        TickThen bare = new TickThen{value: 1 ether}(ORIGIN, address(feed), THRESHOLD, false, DEST);
        vm.prank(SYSTEM);
        bare.react(_record(1600_00000000, address(this), address(feed)));
        assertFalse(bare.fired());
        assertEq(MockSystem(payable(SYSTEM)).callbackCount(), 0);
    }

    function test_setRecipient_only_once_and_only_owner() public {
        vm.expectRevert(TickThen.DestAlreadySet.selector);
        stop.setRecipient(address(0x1));

        TickThen other = new TickThen(ORIGIN, address(feed), THRESHOLD, false, DEST);
        vm.prank(address(0x9));
        vm.expectRevert(TickThen.NotOwner.selector);
        other.setRecipient(address(desk));
    }

    function test_feed_posts_and_counts() public {
        feed.post(1696_07330656);
        assertEq(feed.tickCount(), 1);
        assertEq(feed.lastPrice(), 1696_07330656);
        vm.expectRevert(TickFeed.PriceZero.selector);
        feed.post(0);
    }
}
