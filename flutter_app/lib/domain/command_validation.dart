// Shared guard for every command that accepts a user-supplied quantity or
// amount (shares, units, deposit/withdraw amount, extra-payment amount).
// Bug fix: the TS port validated each of these with a bare `<=`/`<`
// comparison, which is false for NaN (so NaN silently corrupted state) and
// wrong-signed for negatives (a negative share count could fabricate cash
// or bypass an affordability check). Apply this uniformly instead of
// re-deriving the check per command.
bool isValidPositiveQuantity(num value) => value.isFinite && value > 0;
