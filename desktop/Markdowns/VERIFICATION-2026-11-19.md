# FinGrow verification — 19 November 2026

## Outcome

The audit found four reproducible failures and fixed them. The encrypted local-vault workflow suite then passed 36 of 36 tests. Type checking, the existing 12 portfolio scenarios, 14 regression checks, icon checks, desktop asset build, and Tauri release compilation passed.

This is a scoped verification, not proof that every possible operation is flawless. Some existing regression checks inspect source or simulate states rather than exercise the rendered application; their results are distinct from the real vault and browser tests below.

## Failures reproduced and fixed

| Failure | Cause | Fix and evidence |
| --- | --- | --- |
| Nonexistent documents could be pinned | Pin action did not check document existence | Validate the document before mutating pins; negative workflow test passes |
| Bank balances could be overwritten by investment valuation | Action checked ownership but not investment type | Require investment account type; bank rejection and valid investment update tests pass |
| Cloud linking accepted an unverified password | Desktop action wrote local connection metadata without authenticating | Return an explicit unavailable result and show a desktop explanation without collecting credentials |
| Cloud sync acknowledged unsent operations | Desktop action returned every supplied operation ID without uploading | Return failure with no acknowledged operations; test confirms no false upload success |

The four negative tests failed before these fixes and passed afterward.

## Executed local-vault workflows

The test uses disposable synthetic data in an isolated browser context and exercises the actual desktop actions and IndexedDB encryption code.

- Signup validation, encrypted account creation, duplicate account rejection.
- Bank and investment account creation, malformed balances.
- Income, decimal expense, transfers, same-account rejection, invalid profile rejection.
- Concurrent transaction saves preserve both updates.
- Valid credit card and expired card validation.
- Preference save and invalid preference rejection.
- Financial plan creation, update, invalid retirement age.
- Split group creation, duplicate member normalization, expense creation, unknown payer rejection, settlement, expense deletion, group deletion.
- Invalid file signature rejection, PDF upload and byte-for-byte decrypted-content check.
- Document pin, missing-document rejection, document deletion.
- Investment valuation, rejection of bank account valuation.
- Explicit cloud-link and upload failure when no cloud service is configured.
- Lock clears decrypted state; mutation while locked fails; wrong password fails; correct unlock restores the persisted snapshot.

Reproduce:

1. Run `node scripts/run-desktop-audit.mjs`.
2. Open `scripts/qa-desktop-workflows.html` in a disposable browser context.
3. Read its JSON result: 36 passed, 0 failed. The test creates a new synthetic vault each run and locks it on completion.

## Browser verification

- All seven sections opened at 1280 × 820 and 360 × 640.
- No horizontal page overflow or offscreen main form controls in the narrow-width scan.
- Main transaction, card, financial-plan and document dialogs opened.
- Dialog backdrop bounds matched the full viewport.
- Escape dismissed the dialogs.
- Search listed seven sections, navigated to Money and closed afterward.
- Mobile workspace menu opened and listed all sections and profile controls.
- Earlier checks in this session verified artwork hit targeting, draggable scrollbar movement, circular checkbox appearance and the saved-preferences message.
- Served the actual `out/` bundle over local HTTP. All three portfolio artworks decoded at 1200 × 800. The HTTP page had no console warnings or errors at inspection.
- Direct file preview produced missing-root-relative-asset errors; local HTTP verification established that those packaged artwork files exist and decode correctly.

## Remaining limits and unavailable features

- Cloud linking and remote synchronization are unavailable in this desktop build. The audit repaired the false-success behavior; it did not implement a cloud service.
- External market quote delivery was not verified against a configured provider.
- The desktop valuation action updates an investment balance. It does not establish a durable dated valuation series; long-term return/drawdown tracking is not verified as a complete end-to-end feature.
- Native minimize, close, startup maximization, installation, update/reinstall and operating-system file handling were not re-tested end to end in this audit. Tauri release compilation passed.
- Auto-lock timing over a full real idle interval was not timed in this audit.
- Exhaustive screen-reader, multiple-monitor, high-DPI, very large dataset, disk-failure and corrupted-storage testing was not performed.
- A web production deployment was not verified. This local workspace lacks the Figma deployment CLI; the delivered artifact is the desktop release.

## Delivery

The freshly built standalone executable is `G:/FinGrow-Source/FinGrow-verified.exe`. The running `FinGrow.exe` could not be overwritten because Windows held it open.
