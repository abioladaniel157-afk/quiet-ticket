import { QuietTicketc4d7Abi, QuietTicketc4d7Address } from "../contracts";
import { chain } from "../lib/chain";
import { toHex } from "viem";
import type { Action, Field, Snapshot } from "./types";
import { amount, integer, text, walletAddress } from "./types";

export const address = QuietTicketc4d7Address[chain.id];
export const abi = QuietTicketc4d7Abi;
export const display = {
  "note": "An attendant checks the wallet’s expiry at the workshop. Initial sales are held in the pass contract for the publisher. Renewals pay the current publisher directly. Early renewals extend the current expiry.",
  "empty": "No pass is attached to this wallet. The door pass appears after your first payment.",
  "ledger": "Your door pass",
  "actionTitle": "Access desk",
  "metricLabels": [
    "Passes issued",
    "30-day price",
    "Your expiry"
  ],
  "units": [
    "count",
    "gd",
    "date"
  ],
  "states": [
    "Active",
    "Expired"
  ],
  "mark": "⬡"
};
export function actions(data: Snapshot, account: string): Action[] {
  const result: Action[] = [];
  const flags = data.metrics[3];
  if (flags & 2n) result.push({ button: "Buy 30-day pass", done: "Workshop pass activated", method: "mint", spend: () => data.metrics[1] });
  if (flags & 1n) result.push({ button: "Renew for 30 days", done: "Pass renewed", method: "renew", spend: () => data.metrics[1] });
  if (flags & 4n) result.push({ button: "Collect first-month sales", done: "Pass sales collected", method: "withdraw", args: () => [account] });
  return result;
}
