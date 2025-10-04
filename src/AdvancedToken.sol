// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import "@openzeppelin/contracts/token/ERC20/ERC20.sol";
import "@openzeppelin/contracts/access/Ownable.sol";

contract AdvancedToken is ERC20, Ownable {
    uint256 public constant MAX_SUPPLY = 1_000_000 * 10 ** 18; // 1 million tokens with 18 decimals
    uint256 public totalMinted;
    uint256 public totalBurned;

    error ExceedsMaxSupply();

    constructor(
        uint256 initialSupply
    ) ERC20("Advanced Token", "ADV") Ownable(msg.sender) {
        _mint(msg.sender, initialSupply);
        totalMinted = initialSupply;
    }

    function mint(address to, uint256 amount) external onlyOwner {
        if (totalSupply() + amount > MAX_SUPPLY) {
            revert ExceedsMaxSupply();
        }
        _mint(to, amount);
        totalMinted += amount;
    }

    function burn(uint256 amount) external onlyOwner {
        _burn(msg.sender, amount);
        totalBurned += amount;
    }

    function theoreticalSupply() external view returns (uint256) {
        return totalMinted - totalBurned;
    }
}
