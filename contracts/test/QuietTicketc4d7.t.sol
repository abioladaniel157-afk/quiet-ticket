// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import {Test, Actor} from "@goodbuild/Test.sol";
import {ERC20} from "@openzeppelin/contracts/token/ERC20/ERC20.sol";

interface PaymentObserver { function onFixturePayment() external; }

contract CallbackDollar is ERC20 {
    PaymentObserver private observer;
    uint256 public callbacks;

    constructor() ERC20("Test Dollar", "TEST") {}
    function mint(address to, uint256 amount) external { _mint(to, amount); }
    function observe(PaymentObserver next) external { observer = next; }

    function _update(address from, address to, uint256 amount) internal override {
        super._update(from, to, amount);
        PaymentObserver next = observer;
        if (address(next) != address(0)) {
            delete observer;
            ++callbacks;
            next.onFixturePayment();
        }
    }
}

import {QuietTicketc4d7} from "../QuietTicketc4d7.sol";

contract QuietTicketc4d7Test is Test, PaymentObserver {
    CallbackDollar private gd;
    QuietTicketc4d7 private app;
    Actor private guest;
    Actor private another;
    bool private nestedBlocked;

    function setUp() public {
        gd = new CallbackDollar();
        app = new QuietTicketc4d7(gd, address(this));
        guest = newActor();
        another = newActor();
        gd.mint(address(this), 10000 ether);
        gd.mint(address(guest), 10000 ether);
        gd.approve(address(app), 10000 ether);
        app.mint();
    }

    function testExploitUnauthorizedCall() public {
        expectRevert(guest, address(app), abi.encodeWithSignature("withdraw(address)", address(guest)), "only the publisher collects mint sales");
        expectRevert(guest, address(app), abi.encodeCall(app.renew, ()), "membership must be minted first");
    }

    function testExploitReentrancy() public {
        gd.observe(this);
        app.renew();
        assertEq(gd.callbacks(), 1, "ERC20 observer ran during payment");
        assertTrue(nestedBlocked, "the nested operation was blocked");
        assertEq(app.expires(address(this)), block.timestamp + 60 days, "extended by just one month");
    }

    function onFixturePayment() external {
        require(msg.sender == address(gd));
        try app.renew() {} catch { nestedBlocked = true; }
    }

    function testOwnerIsTheWalletPassedIn() public {
        assertEq(app.owner(), address(this), "the wallet passed in owns the pass");
        guest.exec(address(gd), abi.encodeWithSignature("approve(address,uint256)", address(app), 900 ether));
        guest.exec(address(app), abi.encodeWithSignature("mint()"));
        uint256 before = gd.balanceOf(address(this));
        guest.exec(address(app), abi.encodeCall(app.renew, ()));
        assertEq(gd.balanceOf(address(this)), before + 450 ether, "a renewal pays the owner's wallet");
    }

    
}
