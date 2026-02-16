// SPDX-License-Identifier: MIT
pragma solidity ^0.8.13;

/*
    Library responsible for handling account logic.
    This keeps the Vault contract clean and modular.
*/
library VaultLib {

    // Struct stored inside main contract storage
    struct Account {
        uint256 balance;
        uint256 totalDeposit;
    }

    // Custom errors (gas efficient)
    error InvalidAmount();
    error InsufficientBalance(uint256 available, uint256 requested);

    /*
        Deposit funds into account.
        Uses storage reference, so it modifies original state.
    */
    function deposit(Account storage acc, uint256 amount) internal {
        if (amount == 0) {
            revert InvalidAmount();
        }

        acc.balance += amount;
        acc.totalDeposit += amount;
    }

    /*
        Withdraw funds from account.
        Only updates storage (no ETH transfer here).
        ETH transfer handled in main contract.
    */
    function withdraw(Account storage acc, uint256 amount) internal {
        if (amount == 0) {
            revert InvalidAmount();
        }

        if (amount > acc.balance) {
            revert InsufficientBalance(acc.balance, amount);
        }

        acc.balance -= amount;
    }

    /*
        Read-only getter
    */
    function getBalance(Account storage acc)
        internal
        view
        returns (uint256)
    {
        return acc.balance;
    }
}

/*
    Main Vault contract
*/
contract Vault {

    // Attach library functions to Account struct
    using VaultLib for VaultLib.Account;

    // Each user has their own account
    mapping(address => VaultLib.Account) private accounts;

    /*
        Deposit ETH into vault
    */
    function deposit() external payable {
        accounts[msg.sender].deposit(msg.value);
    }

    /*
        Withdraw ETH safely
        Uses checks-effects-interactions pattern
    */
    function withdraw(uint256 amount) external {

        // 1️⃣ CHECKS + EFFECTS (update state first)
        accounts[msg.sender].withdraw(amount);

        // 2️⃣ INTERACTION (external call)
        (bool success, ) = payable(msg.sender).call{value: amount}("");
        require(success, "ETH transfer failed");
    }

    /*
        View current balance
    */
    function balanceOf(address user)
        external
        view
        returns (uint256)
    {
        return accounts[user].getBalance();
    }

    /*
        View total deposited by user
    */
    function totalDeposited(address user)
        external
        view
        returns (uint256)
    {
        return accounts[user].totalDeposit;
    }
}
