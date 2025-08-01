// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import "@openzeppelin/contracts/access/Ownable.sol";
import "@openzeppelin/contracts/token/ERC20/IERC20.sol";

contract XenniumTokenSale is Ownable {
    IERC20 public immutable xenxToken;

    uint256 public constant TOKEN_RATE = 1000; // 1 POL = 1000 XENX
    uint256 public constant POL_UNIT = 1 ether; // 1 POL in wei
    uint256 public constant MIN_POL = 1e15; // 0.001 POL = 1 XENX

    event TokensPurchased(address indexed buyer, uint256 amount, uint256 cost);
    event FundsWithdrawn(address indexed owner, uint256 amount);
    event TokensWithdrawn(address indexed owner, uint256 amount);

    constructor(address _xenxToken) Ownable(msg.sender) {
        xenxToken = IERC20(_xenxToken);
    }

    receive() external payable {
        buyTokens();
    }

    function buyTokens() public payable {
        require(msg.value >= MIN_POL, "Must send at least 0.001 POL (1 XENX)");

        uint256 tokensToBuy = msg.value * TOKEN_RATE;
        uint256 balance = xenxToken.balanceOf(address(this));
        require(tokensToBuy <= balance, "Not enough tokens in the contract");

        xenxToken.transfer(msg.sender, tokensToBuy);
        emit TokensPurchased(msg.sender, tokensToBuy, msg.value);
    }

    function getTokensForPOL(uint256 polAmountInWei) public pure returns (uint256) {
        return polAmountInWei * TOKEN_RATE;
    }

    function getPOLForTokens(uint256 tokenAmount) public pure returns (uint256) {
        return tokenAmount / TOKEN_RATE;
    }

    function withdrawPOL() external onlyOwner {
        uint256 balance = address(this).balance;
        require(balance > 0, "No POL to withdraw");
        payable(owner()).transfer(balance);
        emit FundsWithdrawn(owner(), balance);
    }

    function withdrawUnsoldTokens() external onlyOwner {
        uint256 remaining = xenxToken.balanceOf(address(this));
        require(remaining > 0, "No tokens to withdraw");
        xenxToken.transfer(owner(), remaining);
        emit TokensWithdrawn(owner(), remaining);
    }
}
