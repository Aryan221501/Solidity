// SPDX-License-Identifier: MIT
pragma solidity ^0.8.26;

library WalletLib {

    struct Wallet {
        uint balance;
    }

    function deposit(Wallet storage w, uint amount) internal {
        w.balance += amount;
    }

    function withdraw(Wallet storage w, uint amount) internal {
        require(w.balance >= amount, "Insufficient");
        w.balance -= amount;
    }
}

contract Bank {

    using WalletLib for WalletLib.Wallet;

    mapping(address => WalletLib.Wallet) private wallets;

    function deposit() public payable {
        wallets[msg.sender].deposit(msg.value);
    }

    function withdraw(uint amount) public {
        wallets[msg.sender].withdraw(amount);
        payable(msg.sender).transfer(amount);
    }

    function getBalance() public view returns (uint) {
        return wallets[msg.sender].balance;
    }
}
