// SPDX-License-Identifier: MIT
pragma solidity ^0.8.29;

import { ISystemContract } from "@reactive/src/interfaces/ISystemContract.sol";
import { IReactive } from "@reactive/src/interfaces/IReactive.sol";
import { AbstractReactive } from "@reactive/src/base/AbstractReactive.sol";

/// @title TickThen
/// @notice A leave-running stop on Reactive Network. Subscribes to `TickFeed.Tick`
///         on an origin chain. When a tick crosses the threshold, it requests a
///         callback to `StopDesk.fired` on the destination chain. The stop fires
///         once.
contract TickThen is AbstractReactive {
    uint256 public constant PRICE_DECIMALS = 8;
    uint64 public constant CALLBACK_GAS = 1_000_000;
    uint256 public constant TICK_TOPIC0 = uint256(keccak256("Tick(address,uint256,uint256)"));

    uint256 public immutable originChainId;
    address public immutable feed;
    uint256 public immutable threshold;
    bool public immutable fireWhenAbove;
    uint256 public immutable destChainId;
    address public immutable owner;

    address public dest;
    bool public fired;

    event RecipientSet(address indexed dest);
    event Crossed(uint256 price, uint256 threshold, bool above);

    error NotOwner();
    error DestAlreadySet();
    error DestZero();

    constructor(
        uint256 originChainId_,
        address feed_,
        uint256 threshold_,
        bool fireWhenAbove_,
        uint256 destChainId_
    ) payable {
        originChainId = originChainId_;
        feed = feed_;
        threshold = threshold_;
        fireWhenAbove = fireWhenAbove_;
        destChainId = destChainId_;
        owner = msg.sender;

        SYSTEM.subscribe(
            originChainId_,
            feed_,
            TICK_TOPIC0,
            REACTIVE_IGNORE,
            REACTIVE_IGNORE,
            REACTIVE_IGNORE
        );
    }

    /// @notice Set the StopDesk address once, after it has been deployed with
    ///         this contract as its authorized sender.
    function setRecipient(address dest_) external {
        if (msg.sender != owner) revert NotOwner();
        if (dest != address(0)) revert DestAlreadySet();
        if (dest_ == address(0)) revert DestZero();
        dest = dest_;
        emit RecipientSet(dest_);
    }

    /// @inheritdoc IReactive
    function react(LogRecord calldata log_) external onlySystem {
        if (fired) return;
        if (log_.contractAddress != feed) return;
        if (log_.topic0 != TICK_TOPIC0) return;

        (uint256 price,) = abi.decode(log_.data, (uint256, uint256));
        bool crossed = fireWhenAbove ? price >= threshold : price <= threshold;
        if (!crossed) return;

        address recipient = dest;
        if (recipient == address(0)) return;

        fired = true;
        emit Crossed(price, threshold, fireWhenAbove);

        SYSTEM.requestCallbackV_1_0(
            ISystemContract.CallbackConfiguration_V_1_0({
                chainId: destChainId,
                recipient: recipient,
                gasLimit: CALLBACK_GAS,
                payload: abi.encodeWithSignature(
                    "fired(address,uint256,uint256,bool)",
                    address(0),
                    price,
                    threshold,
                    fireWhenAbove
                )
            })
        );
    }

    function coverDebt() external {
        _coverDebt();
    }
}
