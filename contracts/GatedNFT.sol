// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

/**
 * @title GatedNFT
 * @dev ERC721-based Gated NFT where only admin and contract owner
 * can mint or transfer tokens. Token holders cannot transfer them.
 */

import "@openzeppelin/contracts/token/ERC721/ERC721.sol";
import "@openzeppelin/contracts/access/Ownable.sol";

contract GatedNFT is ERC721, Ownable {
    
    // Token counter for incremental IDs
    uint256 private _tokenIdCounter;

    // Mapping to store token URIs if you want metadata
    mapping(uint256 => string) private _tokenURIs;
    
    // Mapping to track admin addresses
    mapping(address => bool) private _admins;
    
    // Events for admin management
    event AdminAdded(address indexed admin);
    event AdminRemoved(address indexed admin);

    constructor() ERC721("GatedToken", "GT") Ownable(msg.sender) {}

    /**
     * @notice Mints a new gated NFT to a user.
     * @param to The address of the wallet receiving the token.
     * @param uri Metadata URI 
     */
    function mintToken(address to, string memory uri) external {
        require(
            msg.sender == owner() || _admins[msg.sender], 
            "Gated: only owner or admin can mint"
        );
        
        _tokenIdCounter++;
        uint256 tokenId = _tokenIdCounter;

        _safeMint(to, tokenId);
        _setTokenURI(tokenId, uri);
    }
    
    /**
     * @notice Add an admin address
     * @param admin Address to add as admin
     */
    function addAdmin(address admin) external onlyOwner {
        require(admin != address(0), "Gated: cannot add zero address");
        require(!_admins[admin], "Gated: already an admin");
        
        _admins[admin] = true;
        emit AdminAdded(admin);
    }
    
    /**
     * @notice Remove an admin address
     * @param admin Address to remove as admin
     */
    function removeAdmin(address admin) external onlyOwner {
        require(_admins[admin], "Gated: not an admin");
        
        _admins[admin] = false;
        emit AdminRemoved(admin);
    }
    
    /**
     * @notice Check if an address is an admin
     * @param account Address to check
     * @return bool True if admin
     */
    function isAdmin(address account) external view returns (bool) {
        return _admins[account];
    }

    /**
     * @dev Sets token URI (internal).
     */
    function _setTokenURI(uint256 tokenId, string memory uri) internal {
        _tokenURIs[tokenId] = uri;
    }

    /**
     * @notice Returns the token metadata URI.
     */
    function tokenURI(
        uint256 tokenId
    ) public view override returns (string memory) {
        return _tokenURIs[tokenId];
    }

    /**
     * @notice Restricts all transfers — only owner or admin can transfer tokens.
     * Users cannot transfer their tokens.
     * 
     * Note: _update is called for minting, burning, and transfers.
     * The 'auth' parameter is the address authorizing the operation.
     */
    function _update(
        address to,
        uint256 tokenId,
        address auth
    ) internal override returns (address) {
        // Check if this is a burn operation (to == address(0))
        // Burns are allowed in this contract
        
        // For non-burn operations (mint or transfer), check authorization
        // Only owner or admin can perform these operations
        // Note: mintToken already checks permissions before calling this
        //       So we only need to check transfers here
        if (to != address(0) && _ownerOf(tokenId) != address(0)) {
            // This is a transfer of an existing token
            require(
                auth == owner() || _admins[auth],
                "Gated: only owner or admin can transfer"
            );
        }
        return super._update(to, tokenId, auth);
    }

    // Note: transferFrom and safeTransferFrom are inherited from ERC721.
    // Access control is enforced in _update() above.

    /**
     * @notice Prevents token approvals (users can't delegate control).
     */
    function approve(address to, uint256 tokenId) public override {
        revert("Gated: approvals disabled");
    }

    function setApprovalForAll(
        address operator,
        bool approved
    ) public override {
        revert("Gated: approvals disabled");
    }
}
