// SPDX-License-Identifier: MIT
pragma solidity ^0.8.29;

/// @title TickFeed
/// @notice A simple on-chain price tick source. Prices are USD with 8 decimals.
/// @dev For the demo, anyone may post a tick. A production feed would be an
///      oracle or a Uniswap pool, which this contract is not.
contract TickFeed {
    event Tick(address indexed poster, uint256 price, uint256 at);

    uint256 public constant PRICE_DECIMALS = 8;

    uint256 public lastPrice;
    uint256 public lastPostedAt;
    uint256 public tickCount;

    error PriceZero();

    /// @notice Post a tick. `price` is USD with 8 decimals (e.g. $1,696.07 is 169607000000).
    function post(uint256 price) external {
        if (price == 0) revert PriceZero();
        lastPrice = price;
        lastPostedAt = block.timestamp;
        tickCount += 1;
        emit Tick(msg.sender, price, block.timestamp);
    }
}
