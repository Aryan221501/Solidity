# Solidity Training Project

A collection of Solidity smart contracts and training materials for learning blockchain development.

## 📋 Overview

This repository contains Solidity smart contracts, examples, and exercises created during blockchain development training. The project covers fundamental to advanced concepts in Ethereum smart contract development.

## 🚀 Getting Started

### Prerequisites

- [Node.js](https://nodejs.org/) (v14+ recommended)
- [npm](https://www.npmjs.com/) or [yarn](https://yarnpkg.com/)
- [Hardhat](https://hardhat.org/) or [Truffle](https://trufflesuite.com/)
- [MetaMask](https://metamask.io/) browser extension (for testing)

### Installation

```bash
# Clone the repository
git clone https://github.com/yourusername/SOLIDITY.git

# Navigate to the project directory
cd SOLIDITY

# Install dependencies
npm install
```

## 🛠️ Tech Stack

- **Solidity** - Smart contract programming language
- **Hardhat/Truffle** - Development framework
- **Ethers.js/Web3.js** - Ethereum JavaScript library
- **OpenZeppelin** - Smart contract library

## 📁 Project Structure

```
SOLIDITY/
├── contracts/       # Smart contract files
├── scripts/         # Deployment scripts
├── test/           # Test files
├── artifacts/      # Compiled contracts
└── README.md       # Project documentation
```

## 🧪 Testing

```bash
# Run all tests
npm test

# Run specific test file
npm test test/ContractName.test.js
```

## 🚢 Deployment

```bash
# Deploy to local network
npx hardhat run scripts/deploy.js

# Deploy to testnet (e.g., Sepolia)
npx hardhat run scripts/deploy.js --network sepolia

# Deploy to mainnet
npx hardhat run scripts/deploy.js --network mainnet
```

## 📚 Learning Resources

- [Solidity Documentation](https://docs.soliditylang.org/)
- [Ethereum.org](https://ethereum.org/en/developers/)
- [OpenZeppelin Docs](https://docs.openzeppelin.com/)
- [Hardhat Documentation](https://hardhat.org/getting-started/)

## 🤝 Contributing

Contributions, issues, and feature requests are welcome! Feel free to check the issues page.

## 📝 License

This project is licensed under the MIT License - see the [LICENSE](LICENSE) file for details.

## 👤 Author

**Your Name**

- GitHub: [@yourusername](https://github.com/yourusername)

## ⭐ Show your support

Give a ⭐️ if this project helped you learn Solidity!

---

**Note:** This is a training project. Do not use these contracts in production without proper auditing and testing.
