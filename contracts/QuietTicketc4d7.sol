// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;
import {IERC20} from "@openzeppelin/contracts/token/ERC20/IERC20.sol";
import {SafeERC20} from "@openzeppelin/contracts/token/ERC20/utils/SafeERC20.sol";

import {GoodNFT} from "./goodbuild/GoodNFT.sol";

error CredentialIsNonTransferable();

abstract contract CampusCredential is GoodNFT {
    mapping(address => uint256) public credentialOf;

    // owner_ is the person's own wallet, never msg.sender: the daily contract deploys this with CREATE2.
    constructor(string memory name_, string memory symbol_, IERC20 token_, uint256 price_, uint256 cap_, address owner_)
        GoodNFT(name_, symbol_, token_, price_, cap_, 1, "", owner_) {}

    function _update(address to, uint256 id, address auth) internal virtual override returns (address) {
        if (!(_ownerOf(id) == address(0) && to != address(0))) revert CredentialIsNonTransferable();
        address from = super._update(to, id, auth);
        credentialOf[to] = id;
        return from;
    }
}

error PassRequired();

contract QuietTicketc4d7 is CampusCredential {
    using SafeERC20 for IERC20;
    struct Entry {
        uint256 id;
        string title;
        address person;
        uint256 amount;
        uint8 state;
    }

    mapping(address => uint256) public expires;
    event Renewed(address indexed holder, uint256 until);

    constructor(IERC20 gd_, address owner_) CampusCredential("Quiet Ticket", "MAKE", gd_, 450 ether, 2000, owner_) {}

    function _update(address to, uint256 id, address auth) internal override returns (address) {
        address previous = super._update(to, id, auth);
        expires[to] = block.timestamp + 30 days;
        return previous;
    }

    function renew() external nonReentrant {
        uint256 old = expires[_msgSender()];
        if (old == 0) revert PassRequired();
        uint256 until = (old > block.timestamp ? old : block.timestamp) + 30 days;
        expires[_msgSender()] = until;
        payToken.safeTransferFrom(_msgSender(), owner(), price);
        emit Renewed(_msgSender(), until);
    }

    function dashboard(address user) external view returns (uint256[4] memory m, Entry[] memory rows) {
        uint256 id = credentialOf[user];
        uint256 until = expires[user];
        uint256 flags = id > 0 ? 1 : totalMinted < maxSupply ? 2 : 0;
        if (user == owner()) flags |= 4;
        m = [totalMinted, price, until, flags];
        rows = new Entry[](id > 0 ? 1 : 0);
        if (id > 0) rows[0] = Entry(id, "Makerspace access", user, price, until > block.timestamp ? 0 : 1);
    }
}
