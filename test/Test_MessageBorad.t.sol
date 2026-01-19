//SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import "lib/forge-std/src/Test.sol";
import "src/MessageBoard.sol";

contract Test_MessageBoard is Test {
    address public deployer = address(0x123);
    address public user = address(0x234);
    MessageBoard c;
    function setUp() public {
        vm.prank(deployer);
        c = new MessageBoard();
    }

    function test_validateTool(string memory content) public {
        vm.assume(bytes(content).length <= c.getMAX_MESSAGE_BYTES()); // 防止fuzzing的太长了,导致OOF
        bytes32 messageHash = keccak256(bytes(content));
        vm.prank(user);
        bool valid = c.validateMessage(content, messageHash);
        assertEq(valid, true);
    }

    function test_postMessage(string memory content) public {
        uint256 maxMessageBytesLen = c.getMAX_MESSAGE_BYTES();
        vm.assume(bytes(content).length <= maxMessageBytesLen);
        vm.prank(user);
        vm.expectEmit(true, true, true, true);
        emit MessageBoard.MessagePosted(
            user,
            keccak256(bytes(content)),
            content,
            uint40(block.timestamp)
        );
        c.postMessage(content);
    }

    function test_postMessage_messageTooLong_shouldRevert() public {
        uint256 maxMessageBytesLen = c.getMAX_MESSAGE_BYTES();
        bytes memory raw = new bytes(maxMessageBytesLen + 1);
        for (uint256 i = 0; i < raw.length; i++) {
            raw[i] = bytes1("a");
        }
        string memory content = string(raw);
        vm.prank(user);
        vm.expectRevert(MessageBoard.ExceedMaxMessageBytesLen.selector);
        c.postMessage(content);
    }
}
