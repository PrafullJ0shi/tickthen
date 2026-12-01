// SPDX-License-Identifier: MIT
pragma solidity ^0.8.29;

/// @notice Test stand-in for the destination-chain callback proxy.
///         Delivers a payload after injecting `reactive` as the first address.
contract MockProxy {
    receive() external payable {}

    function debt(address) external pure returns (uint256) {
        return 0;
    }

    /// @notice Overwrite the first 20 bytes of the payload with `reactive` and call `target`.
    function deliver(address target, address reactive, bytes memory payload) external returns (bool ok, bytes memory ret) {
        require(payload.length >= 36, "payload");
        // The first 4 bytes are the selector; the next 32 are the first (address) argument.
        assembly {
            mstore(add(payload, 36), reactive)
        }
        (ok, ret) = target.call(payload);
        require(ok, "callback failed");
    }
}
