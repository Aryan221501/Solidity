// SPDX-License-Identifier: MIT
// License identifier for the contract
pragma solidity ^0.8.20;
// Specifying Solidity compiler version

/**
 * @title ERC-721 Interface (Non-Fungible Token Standard)
 */
// Interface defining the ERC721 standard functions
interface IERC721 {
    // Event emitted when a token is transferred
    event Transfer(address indexed from, address indexed to, uint256 indexed tokenId);
    // Event emitted when approval is granted for a specific token
    event Approval(address indexed owner, address indexed approved, uint256 indexed tokenId);
    // Event emitted when operator approval is set for all tokens
    event ApprovalForAll(address indexed owner, address indexed operator, bool approved);

    // Returns the number of tokens owned by an address
    function balanceOf(address owner) external view returns (uint256 balance);
    // Returns the owner of a specific token
    function ownerOf(uint256 tokenId) external view returns (address owner);
    // Transfers a token from one address to another
    function transferFrom(address from, address to, uint256 tokenId) external;
    // Approves another address to transfer a specific token
    function approve(address to, uint256 tokenId) external;
    // Sets or revokes approval for an operator to manage all tokens
    function setApprovalForAll(address operator, bool approved) external;
    // Returns the approved address for a specific token
    function getApproved(uint256 tokenId) external view returns (address operator);
    // Checks if an operator is approved for all tokens of an owner
    function isApprovedForAll(address owner, address operator) external view returns (bool);
    // Safely transfers a token with receiver check
    function safeTransferFrom(address from, address to, uint256 tokenId) external;
    // Safely transfers a token with data and receiver check
    function safeTransferFrom(address from, address to, uint256 tokenId, bytes calldata data) external;
}

/**
 * @title ERC-721 Token Receiver Interface
 */
// Interface that contracts must implement to receive ERC721 tokens safely
interface IERC721Receiver {
    // Function called when receiving an ERC721 token
    function onERC721Received(
        address operator,
        address from,
        uint256 tokenId,
        bytes calldata data
    ) external returns (bytes4);
}

// Main ERC721 contract implementing the interface
contract MyERC721 is IERC721 {
    // ======================== Storage ========================
    // Mapping from token ID to owner address
    mapping(uint256 => address) private _owners;
    // Mapping from owner address to token count
    mapping(address => uint256) private _balances;
    // Mapping from token ID to approved address
    mapping(uint256 => address) private _tokenApprovals;
    // Mapping from owner to operator approvals
    mapping(address => mapping(address => bool)) private _operatorApprovals;

    // Counter for the next token ID to mint
    uint256 private _nextTokenId = 0;

    // ======================== Minting ========================
    // Public function to mint a new token
    function mint(address to) external {
        // Call internal mint function
        _mint(to);
    }

    // Internal function to mint a token
    function _mint(address to) internal {
        // Ensure minting to a valid address
        require(to != address(0), "MyERC721: mint to zero address");

        // Get the current token ID and increment counter
        uint256 tokenId = _nextTokenId++;
        // Ensure token doesn't already exist
        require(_owners[tokenId] == address(0), "MyERC721: token already minted");

        // Increment balance of recipient
        _balances[to] += 1;
        // Set owner of the new token
        _owners[tokenId] = to;

        // Emit transfer event from zero address (mint)
        emit Transfer(address(0), to, tokenId);
    }

    // ======================== Transfers ========================
    // External function to transfer a token
    function transferFrom(address from, address to, uint256 tokenId) external override {
        // Check if caller is owner or approved
        require(_isApprovedOrOwner(msg.sender, tokenId), "MyERC721: not owner nor approved");
        // Execute the transfer
        _transfer(from, to, tokenId);
    }

    // External function to safely transfer a token without data
    function safeTransferFrom(address from, address to, uint256 tokenId) external override {
        // Call the overloaded version with empty data
        safeTransferFrom(from, to, tokenId, "");
    }

    // External function to safely transfer a token with custom data
    function safeTransferFrom(
        address from,
        address to,
        uint256 tokenId,
        bytes memory data
    ) public override {
        // Check if caller is owner or approved
        require(_isApprovedOrOwner(msg.sender, tokenId), "MyERC721: not owner nor approved");
        // Execute safe transfer with receiver check
        _safeTransfer(from, to, tokenId, data);
    }

    // Internal function to execute transfer logic
    function _transfer(address from, address to, uint256 tokenId) internal {
        // Verify the from address is the actual owner
        require(ownerOf(tokenId) == from, "MyERC721: incorrect owner");
        // Prevent transfer to zero address (burn should be explicit)
        require(to != address(0), "MyERC721: transfer to zero address");

        // Clear any existing approval for this token
        delete _tokenApprovals[tokenId];

        // Decrease balance of sender
        _balances[from] -= 1;
        // Increase balance of recipient
        _balances[to] += 1;
        // Update owner of the token
        _owners[tokenId] = to;

        // Emit transfer event
        emit Transfer(from, to, tokenId);
    }

    // Internal function to safely transfer with receiver validation
    function _safeTransfer(
        address from,
        address to,
        uint256 tokenId,
        bytes memory data
    ) internal {
        // Execute the transfer
        _transfer(from, to, tokenId);
        // Check if recipient can receive ERC721 tokens
        require(
            _checkOnERC721Received(from, to, tokenId, data),
            "MyERC721: transfer to non ERC721Receiver"
        );
    }

    // Internal function to check if recipient can receive tokens
    function _checkOnERC721Received(
        address from,
        address to,
        uint256 tokenId,
        bytes memory data
    ) internal returns (bool) {
        // Check if recipient is a contract (has code)
        if (to.code.length == 0) return true;

        // Try calling onERC721Received on the recipient contract
        try IERC721Receiver(to).onERC721Received(
            msg.sender,
            from,
            tokenId,
            data
        ) returns (bytes4 retval) {
            // Check if return value matches the expected selector
            return retval == IERC721Receiver.onERC721Received.selector;
        } catch {
            // If call fails, return false
            return false;
        }
    }

    // ======================== Approvals ========================
    // Function to approve an address to transfer a specific token
    function approve(address to, uint256 tokenId) external override {
        // Get the owner of the token
        address owner = ownerOf(tokenId);
        // Prevent approval to current owner
        require(to != owner, "MyERC721: approval to owner");
        // Check if caller is owner or approved operator
        require(
            msg.sender == owner || isApprovedForAll(owner, msg.sender),
            "MyERC721: not owner nor operator"
        );

        // Set the approved address for this token
        _tokenApprovals[tokenId] = to;
        // Emit approval event
        emit Approval(owner, to, tokenId);
    }

    // Function to set operator approval for all tokens
    function setApprovalForAll(address operator, bool approved) external override {
        // Prevent self-approval
        require(operator != msg.sender, "MyERC721: approve to caller");
        // Set operator approval status
        _operatorApprovals[msg.sender][operator] = approved;
        // Emit approval for all event
        emit ApprovalForAll(msg.sender, operator, approved);
    }

    // ======================== Views ========================
    // Returns the number of tokens owned by an address
    function balanceOf(address owner) external view override returns (uint256) {
        // Ensure valid address query
        require(owner != address(0), "MyERC721: zero address");
        // Return the balance
        return _balances[owner];
    }

    // Returns the owner of a token
    function ownerOf(uint256 tokenId) public view override returns (address) {
        // Get the owner from storage
        address owner = _owners[tokenId];
        // Ensure token exists
        require(owner != address(0), "MyERC721: nonexistent token");
        // Return the owner address
        return owner;
    }

    // Returns the approved address for a token
    function getApproved(uint256 tokenId) external view override returns (address) {
        // Check if token exists
        require(_exists(tokenId), "MyERC721: nonexistent token");
        // Return the approved address
        return _tokenApprovals[tokenId];
    }

    // Checks if an operator is approved for all tokens
    function isApprovedForAll(address owner, address operator)
        public
        view
        override
        returns (bool)
    {
        // Return the approval status from mapping
        return _operatorApprovals[owner][operator];
    }

    // ======================== Internal helpers ========================
    // Checks if a token exists
    function _exists(uint256 tokenId) internal view returns (bool) {
        // Token exists if it has an owner
        return _owners[tokenId] != address(0);
    }

    // Checks if an address is owner or approved for a token
    function _isApprovedOrOwner(address spender, uint256 tokenId)
        internal
        view
        returns (bool)
    {
        // Get the token owner
        address owner = ownerOf(tokenId);
        // Return true if spender is owner, approved, or operator
        return (
            spender == owner ||
            _tokenApprovals[tokenId] == spender ||
            isApprovedForAll(owner, spender)
        );
    }
}

