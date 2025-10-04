// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import "forge-std/Test.sol";
import "forge-std/StdInvariant.sol";
import "../src/AdvancedToken.sol";

contract Handler is Test {
    AdvancedToken internal token;
    address[] internal users;
    mapping(address => uint) internal userIndex;
    uint256 public balanceSum;

    function setBalanceSum(uint256 _balanceSum) external {
        balanceSum = _balanceSum;
    }

    constructor(AdvancedToken _token) {
        token = _token;
    }

    function addUser(address user) external {
        if (userIndex[user] == 0 && (user != address(0))) {
            userIndex[user] = users.length + 1;
            users.push(user);
        }
    }

    function transfer(
        uint256 fromIndex,
        uint256 toIndex,
        uint256 amount
    ) external {
        if (users.length == 0) {
            return;
        }
        address from = users[fromIndex % users.length];
        address to = users[toIndex % users.length];

        if (from == to) {
            return;
        }

        uint256 balance = token.balanceOf(from);
        vm.assume(amount > 0 && amount <= balance);

        vm.prank(from);
        token.transfer(to, amount);
    }

    function burn(uint256 idx, uint96 amount) external {
        if (users.length == 0) {
            return;
        }
        address user = users[idx % users.length];
        uint256 balance = token.balanceOf(user);
        vm.assume(amount > 0 && amount <= balance);

        vm.prank(user);
        token.burn(amount);
        balanceSum -= amount;
    }

    function mint(uint256 toIndex, uint96 amount) external {
        if (users.length == 0) {
            return;
        }
        address to = users[toIndex % users.length];
        address owner = token.owner();

        uint256 maxAmount = token.MAX_SUPPLY() - token.totalSupply();
        vm.assume(amount > 0 && amount <= maxAmount);

        vm.prank(owner);
        token.mint(to, amount);
        balanceSum += amount;
    }
}

contract InvariantTest is StdInvariant, Test {
    AdvancedToken internal token;
    Handler internal handler;

    function setUp() public {
        token = new AdvancedToken(100_000 * 10 ** 18);
        handler = new Handler(token);
        handler.addUser(msg.sender);
        handler.addUser(address(this));
        handler.addUser(address(0x123456));
        handler.addUser(address(0xabcdef));
        handler.addUser(address(0xdeadbeef));

        handler.setBalanceSum(100_000 * 10 ** 18);
        targetContract(address(handler));
    }

    //leyes físicas
    // Invariant 1
    function invariant_totalSupplyIsConsistent() public view {
        assertEq(
            token.totalSupply(),
            token.theoreticalSupply(),
            "Total supply is inconsistent"
        );
    }

    // Invariant 2
    function invariant_supplyDoesNotExceedMax() public view {
        assertLe(
            token.totalSupply(),
            token.MAX_SUPPLY(),
            "Total supply exceeds max supply"
        );
    }
}
