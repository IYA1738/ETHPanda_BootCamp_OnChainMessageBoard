//SPDX-License-Identifier:MIT
pragma solidity ^0.8.20;

contract MessageBoard {
    struct Message {
        bytes32 messageHash;
        uint40 timestamp;
    }

    mapping(address => Message[]) public messages;

    event MessagePosted(
        address indexed sender,
        bytes32 messageHash,
        string message,
        uint40 timestamp
    );

    error RejectETH();
    error ExceedMaxMessageBytesLen();

    uint256 public constant MAX_MESSAGE_BYTES = 256;

    constructor() {}

    fallback() external payable {
        revert RejectETH();
    }

    receive() external payable {
        revert RejectETH();
    }

    function validateMessage(
        string memory _message,
        bytes32 _messageHash
    ) external pure returns (bool) {
        return keccak256(bytes(_message)) == _messageHash;
    }

    function postMessage(string memory _message) external {
        uint256 len = bytes(_message).length;
        if (len > MAX_MESSAGE_BYTES) {
            revert ExceedMaxMessageBytesLen(); // 不允许过长的消息，防止out of gas
        }
        _postMessage(_message);
    }

    function _postMessage(string memory _message) internal {
        bytes32 _messageHash = keccak256(bytes(_message));
        messages[msg.sender].push(
            Message(_messageHash, uint40(block.timestamp))
        );
        emit MessagePosted(
            // 链上不存string，只存对应的hash，实际内容emit出来给后端处理
            msg.sender,
            _messageHash,
            _message,
            uint40(block.timestamp)
        );
    }

    function getMAX_MESSAGE_BYTES() external pure returns (uint256) {
        return MAX_MESSAGE_BYTES;
    }
}
