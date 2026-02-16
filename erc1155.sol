// SPDX-License-Identifier: MIT
// License identifier for the contract
pragma solidity ^0.8.20;
// Specifying Solidity compiler version

/**
 * @title ERC-1155 Interface (Multi Token Standard)
 */
// Interface defining the ERC1155 standard functions
interface IERC1155 {
    // Event emitted when tokens are transferred
    event TransferSingle(address indexed operator, address indexed from, address indexed to, uint256 id, uint256 value);
    // Event emitted when batch tokens are transferred
    event TransferBatch(address indexed operator, address indexed from, address indexed to, uint256[] ids, uint256[] values);
    // Event emitted when approval is set for all tokens
    event ApprovalForAll(address indexed account, address indexed operator, bool approved);
    // Event emitted when token URI changes
    event URI(string value, uint256 indexed id);

    // Returns the balance of a specific token for an account
    function balanceOf(address account, uint256 id) external view returns (uint256);
    // Returns the balances of multiple tokens for multiple accounts
    function balanceOfBatch(address[] calldata accounts, uint256[] calldata ids) external view returns (uint256[] memory);
    // Sets or revokes approval for an operator to manage all tokens
    function setApprovalForAll(address operator, bool approved) external;
    // Checks if an operator is approved for all tokens of an owner
    function isApprovedForAll(address account, address operator) external view returns (bool);
    // Safely transfers a single token type
    function safeTransferFrom(address from, address to, uint256 id, uint256 amount, bytes calldata data) external;
    // Safely transfers multiple token types in batch
    function safeBatchTransferFrom(address from, address to, uint256[] calldata ids, uint256[] calldata amounts, bytes calldata data) external;
}

/**
 * @title ERC-1155 Token Receiver Interface
 */
// Interface that contracts must implement to receive ERC1155 tokens safely
interface IERC1155Receiver {
    // Function called when receiving a single token type
    function onERC1155Received(
        address operator,
        address from,
        uint256 id,
        uint256 value,
        bytes calldata data
    ) external returns (bytes4);
    
    // Function called when receiving multiple token types
    function onERC1155BatchReceived(
        address operator,
        address from,
        uint256[] calldata ids,
        uint256[] calldata values,
        bytes calldata data
    ) external returns (bytes4);
}

// Main ERC1155 contract implementing the interface
contract MyERC1155 is IERC1155 {
    // ======================== Storage ========================
    // Mapping from token ID to account address to balance
    mapping(uint256 => mapping(address => uint256)) private _balances;
    // Mapping from account to operator approvals
    mapping(address => mapping(address => bool)) private _operatorApprovals;
    // Mapping from token ID to URI
    mapping(uint256 => string) private _tokenURIs;

    // ======================== Minting ========================
    // Public function to mint a single token type
    function mint(address to, uint256 id, uint256 amount, bytes memory data) external {
        // Call internal mint function
        _mint(to, id, amount, data);
    }

    // Public function to mint multiple token types in batch
    function mintBatch(address to, uint256[] memory ids, uint256[] memory amounts, bytes memory data) external {
        // Call internal batch mint function
        _mintBatch(to, ids, amounts, data);
    }

    // Internal function to mint a single token type
    function _mint(address to, uint256 id, uint256 amount, bytes memory data) internal {
        // Ensure minting to a valid address
        require(to != address(0), "MyERC1155: mint to zero address");
        // Ensure minting a valid amount
        require(amount > 0, "MyERC1155: mint zero amount");

        // Get the current balance
        uint256 currentBalance = _balances[id][to];
        // Increase balance of recipient
        _balances[id][to] = currentBalance + amount;

        // Emit transfer event from zero address (mint)
        emit TransferSingle(msg.sender, address(0), to, id, amount);

        // Check if recipient can receive ERC1155 tokens
        require(
            _checkOnERC1155Received(address(0), to, id, amount, data),
            "MyERC1155: transfer to non ERC1155Receiver"
        );
    }

    // Internal function to mint multiple token types in batch
    function _mintBatch(address to, uint256[] memory ids, uint256[] memory amounts, bytes memory data) internal {
        // Ensure minting to a valid address
        require(to != address(0), "MyERC1155: mint to zero address");
        // Ensure arrays have same length
        require(ids.length == amounts.length, "MyERC1155: ids and amounts length mismatch");

        // Loop through each token type
        for (uint256 i = 0; i < ids.length; i++) {
            // Ensure minting a valid amount
            require(amounts[i] > 0, "MyERC1155: mint zero amount");
            // Get current balance for this token type
            uint256 currentBalance = _balances[ids[i]][to];
            // Increase balance of recipient
            _balances[ids[i]][to] = currentBalance + amounts[i];
        }

        // Emit batch transfer event from zero address (mint)
        emit TransferBatch(msg.sender, address(0), to, ids, amounts);

        // Check if recipient can receive ERC1155 tokens in batch
        require(
            _checkOnERC1155BatchReceived(address(0), to, ids, amounts, data),
            "MyERC1155: transfer to non ERC1155Receiver"
        );
    }

    // ======================== Transfers ========================
    // External function to safely transfer a single token type
    function safeTransferFrom(
        address from,
        address to,
        uint256 id,
        uint256 amount,
        bytes memory data
    ) external override {
        // Check if caller is owner or approved operator
        require(
            from == msg.sender || isApprovedForAll(from, msg.sender),
            "MyERC1155: caller is not owner nor approved"
        );
        // Execute the transfer
        _safeTransferFrom(from, to, id, amount, data);
    }

    // External function to safely transfer multiple token types in batch
    function safeBatchTransferFrom(
        address from,
        address to,
        uint256[] memory ids,
        uint256[] memory amounts,
        bytes memory data
    ) external override {
        // Check if caller is owner or approved operator
        require(
            from == msg.sender || isApprovedForAll(from, msg.sender),
            "MyERC1155: caller is not owner nor approved"
        );
        // Execute the batch transfer
        _safeBatchTransferFrom(from, to, ids, amounts, data);
    }

    // Internal function to execute single token transfer
    function _safeTransferFrom(
        address from,
        address to,
        uint256 id,
        uint256 amount,
        bytes memory data
    ) internal {
        // Ensure transferring to a valid address
        require(to != address(0), "MyERC1155: transfer to zero address");
        // Ensure transferring a valid amount
        require(amount > 0, "MyERC1155: transfer zero amount");

        // Get sender's balance
        uint256 fromBalance = _balances[id][from];
        // Ensure sender has enough balance
        require(fromBalance >= amount, "MyERC1155: insufficient balance");

        // Decrease balance of sender
        _balances[id][from] = fromBalance - amount;
        // Increase balance of recipient
        _balances[id][to] += amount;

        // Emit transfer event
        emit TransferSingle(msg.sender, from, to, id, amount);

        // Check if recipient can receive ERC1155 tokens
        require(
            _checkOnERC1155Received(from, to, id, amount, data),
            "MyERC1155: transfer to non ERC1155Receiver"
        );
    }

    // Internal function to execute batch token transfer
    function _safeBatchTransferFrom(
        address from,
        address to,
        uint256[] memory ids,
        uint256[] memory amounts,
        bytes memory data
    ) internal {
        // Ensure transferring to a valid address
        require(to != address(0), "MyERC1155: transfer to zero address");
        // Ensure arrays have same length
        require(ids.length == amounts.length, "MyERC1155: ids and amounts length mismatch");

        // Loop through each token type
        for (uint256 i = 0; i < ids.length; i++) {
            // Get token ID and amount for this iteration
            uint256 id = ids[i];
            uint256 amount = amounts[i];
            
            // Ensure transferring a valid amount
            require(amount > 0, "MyERC1155: transfer zero amount");
            
            // Get sender's balance for this token type
            uint256 fromBalance = _balances[id][from];
            // Ensure sender has enough balance
            require(fromBalance >= amount, "MyERC1155: insufficient balance");

            // Decrease balance of sender
            _balances[id][from] = fromBalance - amount;
            // Increase balance of recipient
            _balances[id][to] += amount;
        }

        // Emit batch transfer event
        emit TransferBatch(msg.sender, from, to, ids, amounts);

        // Check if recipient can receive ERC1155 tokens in batch
        require(
            _checkOnERC1155BatchReceived(from, to, ids, amounts, data),
            "MyERC1155: transfer to non ERC1155Receiver"
        );
    }

    // Internal function to check if recipient can receive single token
    function _checkOnERC1155Received(
        address from,
        address to,
        uint256 id,
        uint256 amount,
        bytes memory data
    ) internal returns (bool) {
        // Check if recipient is a contract (has code)
        if (to.code.length == 0) return true;

        // Try calling onERC1155Received on the recipient contract
        try IERC1155Receiver(to).onERC1155Received(
            msg.sender,
            from,
            id,
            amount,
            data
        ) returns (bytes4 retval) {
            // Check if return value matches the expected selector
            return retval == IERC1155Receiver.onERC1155Received.selector;
        } catch {
            // If call fails, return false
            return false;
        }
    }

    // Internal function to check if recipient can receive batch tokens
    function _checkOnERC1155BatchReceived(
        address from,
        address to,
        uint256[] memory ids,
        uint256[] memory amounts,
        bytes memory data
    ) internal returns (bool) {
        // Check if recipient is a contract (has code)
        if (to.code.length == 0) return true;

        // Try calling onERC1155BatchReceived on the recipient contract
        try IERC1155Receiver(to).onERC1155BatchReceived(
            msg.sender,
            from,
            ids,
            amounts,
            data
        ) returns (bytes4 retval) {
            // Check if return value matches the expected selector
            return retval == IERC1155Receiver.onERC1155BatchReceived.selector;
        } catch {
            // If call fails, return false
            return false;
        }
    }

    // ======================== Approvals ========================
    // Function to set operator approval for all tokens
    function setApprovalForAll(address operator, bool approved) external override {
        // Prevent self-approval
        require(msg.sender != operator, "MyERC1155: setting approval for self");
        // Set operator approval status
        _operatorApprovals[msg.sender][operator] = approved;
        // Emit approval for all event
        emit ApprovalForAll(msg.sender, operator, approved);
    }

    // ======================== Views ========================
    // Returns the balance of a specific token for an account
    function balanceOf(address account, uint256 id) external view override returns (uint256) {
        // Ensure valid address query
        require(account != address(0), "MyERC1155: balance query for zero address");
        // Return the balance
        return _balances[id][account];
    }

    // Returns the balances of multiple tokens for multiple accounts
    function balanceOfBatch(
        address[] memory accounts,
        uint256[] memory ids
    ) external view override returns (uint256[] memory) {
        // Ensure arrays have same length
        require(accounts.length == ids.length, "MyERC1155: accounts and ids length mismatch");

        // Create result array with same length
        uint256[] memory batchBalances = new uint256[](accounts.length);

        // Loop through each account-id pair
        for (uint256 i = 0; i < accounts.length; i++) {
            // Store balance in result array
            batchBalances[i] = _balances[ids[i]][accounts[i]];
        }

        // Return the balances array
        return batchBalances;
    }

    // Checks if an operator is approved for all tokens of an owner
    function isApprovedForAll(address account, address operator)
        public
        view
        override
        returns (bool)
    {
        // Return the approval status from mapping
        return _operatorApprovals[account][operator];
    }
}
