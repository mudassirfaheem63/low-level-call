// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import {ContractB} from "./ContractB.sol";

/// @title ContractA — Assignment 14 (low-level call)
/// @notice ContractA, ContractB ko normal tareeqay se nahi bulata, balkay
///         low-level `address(B).call(...)` se bulata hai. Farq ye hai:
///         - Normal call fail ho to poori transaction revert ho jati hai.
///         - Low-level call fail ho to sirf success flag false aata hai,
///           aur hum khud faisla karte hain ke aagay kya karna hai.
///         - Returned data bytes ki surat mein aata hai, usay
///           abi.decode karke parhna parta hai.
contract ContractA {
    ContractB public contractB;

    event LowLevelCallResult(bool success, uint256 returnedValue);
    event LowLevelCallFailed(bool success);

    constructor(address contractBAddress) {
        contractB = ContractB(contractBAddress);
    }

    /// @notice B.setValue(newValue) ko low-level call se bulata hai,
    ///         success flag check karta hai, aur returned data decode
    ///         karke wapas deta hai.
    /// @return success Call kamyab hua ya nahi.
    /// @return returnedValue B ne jo value return ki (fail par 0).
    function callSetValue(uint256 newValue) public returns (bool success, uint256 returnedValue) {
        bytes memory payload = abi.encodeWithSignature("setValue(uint256)", newValue);

        bytes memory returnData;
        (success, returnData) = address(contractB).call(payload);

        if (success && returnData.length >= 32) {
            returnedValue = abi.decode(returnData, (uint256));
        }

        emit LowLevelCallResult(success, returnedValue);
        return (success, returnedValue);
    }

    /// @notice B ke hamesha-revert karne walay function ko low-level call
    ///         karta hai. Success false aayega, lekin ye function khud
    ///         revert NAHI karega — yehi assignment ka asal point hai.
    /// @return success Hamesha false aana chahiye.
    function callRevertingFunction() public returns (bool success) {
        bytes memory payload = abi.encodeWithSignature("alwaysRevert()");

        (success, ) = address(contractB).call(payload);

        emit LowLevelCallFailed(success);
        return success;
    }
}
