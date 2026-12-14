// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import {ContractA} from "../src/ContractA.sol";
import {ContractB} from "../src/ContractB.sol";

// Forge broadcast cheatcodes ka minimal interface (forge-std ki
// dependency ke baghair deploy script chalane ke liye).
interface Vm {
    function startBroadcast() external;
    function stopBroadcast() external;
}

contract DeployLowLevelCall {
    Vm constant vm = Vm(0x7109709ECfa91a80626fF3989D68f67F5b1DD12D);

    function run() public returns (address contractBAddress, address contractAAddress) {
        vm.startBroadcast();
        ContractB contractB = new ContractB();
        ContractA contractA = new ContractA(address(contractB));
        // Deploy ke foran baad assignment wala kaam bhi kar do:
        // A, B ko low-level call se setValue(42) bulata hai.
        contractA.callSetValue(42);
        vm.stopBroadcast();
        return (address(contractB), address(contractA));
    }
}
