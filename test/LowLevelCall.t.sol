// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import {ContractA} from "../src/ContractA.sol";
import {ContractB} from "../src/ContractB.sol";

contract LowLevelCallTest {
    ContractA contractA;
    ContractB contractB;

    function setUp() public {
        contractB = new ContractB();
        contractA = new ContractA(address(contractB));
    }

    /// Low-level call kamyab: success flag true, returned data sahi,
    /// aur update B ki storage mein hua.
    function testLowLevelCallSucceeds() public {
        (bool success, uint256 returnedValue) = contractA.callSetValue(42);

        require(success, "success flag true hona chahiye");
        require(returnedValue == 42, "returned data 42 hona chahiye");
        require(contractB.value() == 42, "B ki storage mein value 42 honi chahiye");
        require(
            contractB.lastCaller() == address(contractA),
            "B ko msg.sender ContractA nazar aana chahiye"
        );
    }

    /// Failing low-level call: success flag false aata hai,
    /// lekin ContractA khud revert nahi hota.
    function testRevertingCallReturnsFalseWithoutRevertingA() public {
        contractA.callSetValue(42);

        bool success = contractA.callRevertingFunction();

        require(!success, "success flag false hona chahiye");
        // A revert nahi hua, is liye ye line chal rahi hai.
        // B ki purani value bhi waisi ki waisi hai.
        require(contractB.value() == 42, "fail call ke baad B ki value 42 hi rehni chahiye");
    }

    /// Dusri call B ki storage ko dobara update karti hai.
    function testSecondCallUpdatesBStorageAgain() public {
        contractA.callSetValue(42);
        (bool success, uint256 returnedValue) = contractA.callSetValue(7);

        require(success, "dusri call bhi kamyab honi chahiye");
        require(returnedValue == 7, "returned data 7 hona chahiye");
        require(contractB.value() == 7, "B ki value ab 7 honi chahiye");
    }
}
