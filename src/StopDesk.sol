// SPDX-License-Identifier: MIT
pragma solidity ^0.8.29;

import { IPayable } from "@reactive/src/interfaces/IPayable.sol";
import { AbstractCallback } from "@reactive/src/base/AbstractCallback.sol";

/// @title StopDesk
/// @notice Destination-chain record of a stop that has fired. Only the Reactive
///         Network callback proxy may call `fired`, and only on behalf of the
///         reactive contract set at construction.
contract StopDesk is AbstractCallback {
    event StopFired(
        address indexed reactive,
        uint256 price,
        uint256 threshold,
        bool above,
        uint256 at
    );

    uint256 public lastPrice;
    uint256 public lastThreshold;
    bool public lastAbove;
    uint256 public lastFiredAt;
    uint256 public fireCount;

    constructor(IPayable callbackProxy_, address callbackSender_)
        payable
        AbstractCallback(callbackProxy_, callbackSender_)
    {}

    /// @notice Called by the callback proxy. The first argument is overwritten
    ///         by Reactive Network with the reactive contract's address.
    function fired(address reactive_, uint256 price, uint256 threshold, bool above)
        external
        onlyServiceProvider
        onlyCallbackSender(reactive_)
    {
        lastPrice = price;
        lastThreshold = threshold;
        lastAbove = above;
        lastFiredAt = block.timestamp;
        fireCount += 1;
        emit StopFired(reactive_, price, threshold, above, block.timestamp);
    }

    /// @notice Settle outstanding callback debt from this contract's balance.
    function coverDebt() external {
        _coverDebt();
    }
}
