// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

/// @title ContractB — Assignment 14 (low-level call)
/// @notice Ye wo contract hai jisay ContractA low-level `call()` se bulata hai.
///         Is ki storage (value, lastCaller) dekh kar hum confirm karte hain
///         ke update asal mein kahan hua.
contract ContractB {
    uint256 public value;
    address public lastCaller;

    event ValueSet(uint256 newValue, address caller);

    error AlwaysFails();

    /// @notice Value set karta hai aur naya value return bhi karta hai,
    ///         taake ContractA returned data parh kar dikha sake.
    function setValue(uint256 newValue) public returns (uint256) {
        value = newValue;
        lastCaller = msg.sender;
        emit ValueSet(newValue, msg.sender);
        return newValue;
    }

    /// @notice Ye function hamesha revert karta hai. Isay low-level call
    ///         karne par ContractA ko success = false milta hai, lekin
    ///         ContractA khud revert nahi hota — yehi low-level call
    ///         ki khaasiyat hai.
    function alwaysRevert() public pure returns (uint256) {
        revert AlwaysFails();
    }
}
