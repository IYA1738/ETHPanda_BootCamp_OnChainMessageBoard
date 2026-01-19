// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import "forge-std/Script.sol";
import "../src/MessageBoard.sol";

contract DeployMessageBoard is Script {
    function run() external {
        uint256 pk = vm.envUint("PRIVATE_KEY");

        vm.startBroadcast(pk);

        MessageBoard board = new MessageBoard();
        vm.stopBroadcast();

        console2.log("MessageBoard deployed at:", address(board));
    }
}
