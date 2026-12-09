# Implement the adaptive FinGrow workspace in the real web and desktop apps

Work in `G:\FinGrow-Source`. Implement the approved FinGrow redesign, portfolio health engine, offline editing, and real profile synchronization in the production application. Carry the work through implementation, migration compatibility, browser verification, and desktop verification.

The visual reference is `G:\FinGrow-Source\preview-executive-glass.html`. Open it in a browser and inspect all three portfolio states before changing the application. The deliverable is the actual signed-in FinGrow experience on web and desktop. Preserve the standalone HTML as the reference against which the production result can be checked.

## 1. What the finished product should feel like

A person opens FinGrow and unlocks their profile. They immediately see their last saved balances. The interface uses a palette that reflects their recorded financial position. In the main wealth panel, the same ribbed glass sculpture appears in one of three conditions. Its condition and the color of the whole workspace come from the same assessment.

A person can record an expense while offline. Once the device saves the entry, the account balance, ledger, cash flow, health explanation, and artwork all reflect that entry. If the expense moves the profile from steady to under pressure, the blue studio image transitions to the ruby-red studio image. The amount stays legible and the page stays in place. If the expense leaves the profile in the same band, the figures update without replaying the artwork transition.

When the device reconnects, FinGrow syncs the pending changes to the authenticated account. When that person opens the same connected profile on another device, it retrieves the latest records and computes the same result. The person can understand **why the color changed**, **which records informed it**, and **whether their latest edit has reached the other device**.

Implement these product decisions throughout the work:

- The redesign applies to the entire signed-in workspace on both platforms.
- Connected profiles sync finances, holdings, plans, splits, applicable preferences, document metadata, and private uploads.
- Existing desktop vaults connect to a cloud account only through explicit account linking.
- Both web and desktop support reopening and editing an enrolled profile offline.
- Existing private documents can be selected for offline download independently on each device. An upload created offline stays safe locally until acknowledged.
- Support user-recorded investment valuations and market-derived valuations for supported holdings. Show the source and effective date of each.
- Use the three approved **complete landscape images**. In particular, the glass itself must be red in the under-pressure state.

## 2. Start with the application that exists

Read the repository instructions and inspect these entry points before settling the implementation structure:

- `src/app/(frontend)/FinGrowApp.tsx` contains the signed-in workspace, dashboard, navigation, profile switching, local lock behavior, account actions, and several feature screens.
- `src/app/(frontend)/page.tsx` loads authenticated web records from Payload.
- `src/app/(frontend)/actions.ts` and `desktop-actions.ts` implement financial operations for their respective runtimes.
- `src/desktop-entry.tsx`, `src/lib/desktop-store.ts`, and `src/lib/router-shim.ts` show how the desktop build opens its encrypted local vault and propagates local changes.
- `src/app/(frontend)/styles.css`, `scripts/build-desktop.mjs`, and `src-tauri/tauri.conf.json` determine what actually renders and which assets and connections the packaged desktop application can use.
- Inspect the registered collections, generated Payload types, existing document access path, and existing account and transaction validation before changing the data model.

There are three important differences between the current product and the preview:

1. **The app already has a dashboard score.** It calculates a monthly result inside the dashboard and uses amber for part of the middle-state presentation. Consolidate that logic into the shared assessment described below. Remove competing verdicts from the live render path.
2. **The HTML contains demonstration data.** It uses a fixed date, sample balances, illustrative histories, and two devices simulated in one browser. Reuse its artwork and visual decisions. Derive production behavior from authenticated records and real device storage.
3. **Desktop and web have different storage today.** Web uses managed Payload. Desktop has a separately provisioned, password-encrypted local vault. Its `fingrow:sync` event refreshes the current window. Implement an authenticated remote synchronization path for linked profiles.

Preserve existing user edits in the working tree. Use the existing stack and follow the repository’s Make-specific rules. Keep `buildFigmaConfig()`, platform-managed storage, existing Admin and Media collections, and app-user authentication intact. Apply the repository’s required Payload, data-modeling, content, auth, and Next.js guidance to the parts of the work that use them. Prefer additive, backward-compatible changes. Follow the project’s confirmation requirements if a destructive schema or data operation proves necessary.

## 3. Ship the exact approved artwork

This is the most important visual fidelity requirement. The approved images already exist. Extract the three WebP data URLs from the elements matching `.portfolio-scene[data-scene]` in `preview-executive-glass.html`. Save their decoded bytes as project-owned static assets with descriptive names. Each image is **1200 × 800**, with the same camera angle, fluted ribbon, backdrop, and reflective floor.

| State | Source in the preview | Appearance | SHA-256 of approved WebP |
|---|---|---|---|
| Strong | `data-scene="good"` | Intact emerald ribbon, mint highlights, green studio and floor reflection | `61d4a062d7be1dc8973ed0fd601ff29366e1a7c802377fb5aeba40fdc258b5d3` |
| Steady | `data-scene="neutral"` | Sapphire ribbon with two fractures in the glass, blue studio and reflection | `9d96893755c3e51926cfde760010d82b97640bfd9f30a6ce2141fce925f8f395` |
| Under pressure | `data-scene="bad"` | Ruby-red glass segments with visible breaks, crimson studio and warm red reflection | `91016cf1be97bafdb65bf3bfb49c9fea6990612754640859000511b19f0c01d4` |

The cracks are already photographed into the blue glass. The gaps and broken faces are already in the red glass. Render the complete image for the selected state. A card-wide crack overlay, recoloring filter, transparent substitute, newly generated sculpture, or rectangular image slices would change the approved design.

Preserve the full scene in the artwork viewer. Give the dashboard image enough room to recognize the ribbon and its reflection. Blend the left edge into the metrics area as the approved preview does. Keep text away from the brightest ribs. Use the same asset in the card and the enlarged viewer so opening it does not reveal a different composition.

Provide an accessible artwork control equivalent to **Intact**, **Cracked**, or **Shattered**. Opening it displays the active scene at its original aspect ratio. Support keyboard activation, Escape, focus containment, and focus return. Give the enlarged image a useful description.

Package the assets in both runtime distributions. The current desktop build explicitly copies selected public files. Update that packaging step and verify the image URLs inside the installed application. A successful image request from the Next.js development server does not establish that the offline desktop bundle contains it.

## 4. Apply the palettes across the workspace

Use semantic theme variables on the active signed-in workspace. Define roles for canvas, glass surface, elevated surface, primary text, secondary text, divider, active navigation, primary action, secondary action, chart series, chart selection, focus indicator, artwork backdrop, and ambient reflection.

| State | Exact palette | Use |
|---|---|---|
| Strong | `#2E6F40`, `#CFFFDC`, `#68BA7F`, `#253D2C` | Deep pine for the wealth panel and dark text. Forest green for selected navigation and primary actions. Spring green for chart emphasis. Pale mint for reflected light and translucent surfaces. |
| Steady | `#6D8196`, `#ADD8E6`, `#FFFAFA`, `#000080` | Snow for the canvas. Navy for the wealth panel and actions. Powder blue for illuminated edges and supporting chart series. Slate for structure and secondary graphics. Darken text treatments where contrast requires it. |
| Under pressure | `#CD1C18`, `#FFA896`, `#9B1313`, `#38000A` | Oxblood for the wealth panel and high-contrast text. Deep crimson for primary actions. Ruby for selected emphasis. Use peach in reflections and lightly tinted surfaces so prolonged reading stays comfortable. |

Carry over the preview’s serif display headings, restrained italic emphasis, clean interface text, tabular financial figures, thin borders, and layered glass surfaces. Use locally available or appropriately bundled fonts so offline launch preserves the layout. Keep transactions and balances visually more prominent than decorative lighting.

Audit actual computed styles. The application contains inline fills, chart and SVG colors, and late stylesheet overrides. Check active chart bars, sparklines, dropdowns, hover and focus states, selected navigation, modal backdrops, toasts, and empty states. An active blue chart bar in an otherwise red cash-flow chart is a visible defect.

Keep financial and action meanings clear in every palette. Income and expense retain their signs and labels. A normal save action in the red theme must still be distinguishable from deleting a document. Use text, icons, shape, and placement alongside color.

Apply the design to **Overview, Money, Cards & Bills, Grow, Documents, Insights, and Settings**. Include account details, transaction entry, investment records, split groups and settlements, payment forms, document previews, search, notifications, profile switching, privacy controls, and the desktop title bar. Preserve existing navigation and working product flows. The preview’s sidebar names are visual examples, not a requirement to replace the real app’s information architecture.

Use a quiet transition of approximately **550 milliseconds** between complete scenes when an assessed profile crosses a band. Apply the new numbers and status immediately after the local save. A newer state takes precedence during an animation. Opening a profile, switching users, or unlocking a vault should show the correct first scene directly. Keep an **Ambient light** setting for the decorative motion. Honor reduced motion by displaying the destination scene immediately. Lock, sign-out, and privacy masking must also conceal the health verdict, including the artwork, accessible descriptions, and status text.

## 5. Build one financial assessment engine

Implement a small, deterministic TypeScript function shared by web and desktop. A suitable interface is:

```ts
assessPortfolio(profileSnapshot, asOfInstant): PortfolioAssessment
```

The input is one authorized profile’s records, its base currency, its time zone, and the evidence available for the assessment. The result should contain:

- The assessed band or an explicit insufficient-history result.
- The rounded score when an assessment can be made.
- Evaluated and missing components, including the number of eligible points.
- The two most relevant explanations with their actual amounts, ratios, or dates.
- Any verified overdue shortfall and the reason it overrides the normal score.
- The date of the assessment and the effective dates of investment or exchange-rate data used.

Keep DOM access, network requests, animation, storage writes, and chart filters outside this function. Two devices with the same records and assessment time must calculate the same result. Calculate per active profile. Switching from a personal profile to a household or business profile must immediately change the inputs.

Use the most recent **90 profile-calendar days**, including the current day through the assessment instant. Exclude future transactions. Use a persisted IANA profile time zone. For legacy INR profiles without a saved zone, use `Asia/Kolkata` as the documented fallback. Use recorded coverage dates when less than 90 days are available. Compute average monthly spending as eligible spending divided by covered days, multiplied by 30. Treat periods before known coverage as unknown.

Use these prototype scoring constants centrally. Let `clamp(x)` mean a number bounded to the interval from zero to one.

| Component | Maximum | Calculation |
|---|---:|---|
| Cash flow | 30 | `30 × clamp((retainedRate + 0.10) / 0.40)`, where `retainedRate = (externalIncome − spending) / externalIncome`. A 10% deficit earns zero. A 30% surplus earns full points. Confirmed spending with zero income earns zero. With neither meaningful flow nor sufficient evidence, mark the component unavailable. |
| Accessible reserves | 20 | `20 × clamp(accessibleCash / (3 × averageMonthlySpending))`. Include accessible checking, savings, and cash. Exclude securities, undrawn credit, and deposits unavailable for current payments. |
| Net worth | 5 | `5 × clamp(netWorth / averageMonthlySpending)`. Derive net worth from assets less represented liabilities. When there is no meaningful spending denominator, mark this component unavailable. |
| Credit utilization | 15 | `15 × clamp((0.80 − utilization) / 0.60)`. A utilization of 20% or less earns full points. At 80% or more it earns zero. Positive debt with an unknown limit has unknown utilization. |
| Payment coverage | 10 | `10 × clamp(accessibleCash / outstandingDueThrough30Days)`. Include overdue balances and remaining amounts due through the next 30 days. Confirmed absence of dues earns full points. |
| Investment return | 12 | `12 × clamp((flowAdjusted90DayReturn + 0.10) / 0.15)`. A 10% loss earns zero and a 5% gain earns full points. Use measured portfolio performance with dated valuations and external investment flows. |
| Investment drawdown | 8 | `8 × clamp(1 − currentDrawdown / 0.20)`. Measure the drop from the 90-day high of the flow-adjusted investment index. At the high it earns full points. A 20% drawdown earns zero. |

Exclude unavailable components from both earned points and eligible maximum points. Compute `round(100 × earnedPoints / eligibleMaximum)` **once**, at the end. A confirmed absence of borrowing and an unknown credit history are distinct inputs.

Use these bands consistently:

- **70–100** displays **Strong** and the intact green scene.
- **40–69** displays **Steady** and the cracked blue scene.
- **0–39** displays **Under pressure** and the fractured red scene.

Require known accessible balances, at least 30 days of known ledger coverage, and at least 55 eligible points before presenting an ordinary verdict. Until then, use the blue workspace and **Building history**, with a short explanation of what is missing. Keep the damage verdict and numerical score hidden while the profile is unassessed.

**The overdue safeguard takes precedence.** Sum verified unpaid amounts whose due date is earlier than the current profile-calendar day. Subtract `max(0, accessibleCash)`. If the result is positive, show **Under pressure** and lead with the shortfall, even when investment performance is strong or general history is incomplete. A payment due today is upcoming. An overdue amount exactly covered by accessible cash does not trigger the override. After the shortfall clears, compute the normal outcome again.

The **Why this status?** control should answer with evidence, such as *“Accessible cash covers 1.0 month of recorded spending”* or *“₹60,000 is overdue and ₹45,000 is available, leaving ₹15,000 uncovered.”* Distinguish weak performance from missing data. Keep investment forecasts in Grow clearly separate from measured returns.

## 6. Make financial records support the calculation

Use integer minor units for monetary records, preserve generated ID types, and retain currency on every relevant record. Use validated decimal precision for quantities, prices, ratios, and FX rates. Convert to display units at the presentation boundary. Preserve the sign of negative balances and returns.

Implement the accounting behaviors below through the same shared domain rules used by the normal user interfaces:

- An external income or expense changes its selected account exactly once.
- A transfer between two liquid accounts preserves total cash, net worth, external income, and spending.
- Moving cash into investments reduces accessible cash and counts as an investment contribution. The transfer itself creates zero investment return.
- Moving capital out of investments increases available cash without turning the withdrawal into earned income.
- Moving money between two investment accounts stays inside the investment portfolio.
- Recording a credit purchase recognizes spending once. Paying that already-recorded purchase reduces cash and card debt once. Partial payment reduces the amount still due.
- A payment card and an account representing the same liability need an explicit relationship or reconciliation rule. Deduplicate only when that relationship is known.
- A card’s total outstanding balance, a statement’s amount due, and an unpaid overdue amount are different figures. A historical due date alongside a current card balance is insufficient evidence to mark the entire balance overdue.
- Treat plans, hypothetical annual returns, account sparklines, and opening balances according to what they represent. An opening balance is not income. A retirement projection is not an investment valuation.

Add the minimum durable records needed for actual holdings, dated valuations, external investment contributions and withdrawals, statements or obligations, partial payments, and coverage information. Reuse suitable existing records. Provide normal forms to enter, review, and correct the new information so a real user can reach every state without developer controls.

Preserve each financial event’s validated **effective time** separately from the **server commit time**. An expense entered offline before midnight belongs to the date it occurred even if it reaches the server the next morning. Recompute affected periods after backdated edits and corrections.

Respect the profile’s base currency. The schemas support multiple currencies. Use a dated, attributable FX rate for amounts that need conversion. If a necessary rate is unavailable, identify the excluded amount or component and lower coverage accordingly. Never silently add INR, USD, EUR, GBP, AED, or SGD balances as if they were the same unit.

## 7. Support recorded valuations and market prices

Allow people to enter dated investment values for assets they track manually. For holdings that can be priced, store instrument identity, exchange or market identifier, currency, quantity, and the effective time of quantity changes. A ticker alone may identify different securities on different exchanges.

Provide a server-side market-data adapter. Use the project’s configured provider if one exists. Otherwise, **Twelve Data is the proposed first adapter**, subject to the account’s actual instrument coverage, data rights, and update frequency. Keep the provider behind an interface so the health engine consumes normalized observations. Request credentials through the Make environment-variable flow and use them only on the server. The provider documents exchange-qualified batch requests and exchange-dependent coverage. [Batch request documentation](https://support.twelvedata.com/en/articles/5203360-batch-api-requests) · [Exchange coverage](https://twelvedata.com/exchanges?country=India)

For every price, NAV, or FX observation, retain its source, instrument, currency, effective timestamp, and retrieval timestamp. Distinguish live quotes, delayed quotes, end-of-day values, recorded valuations, and cached observations. Use the update frequency actually available for that instrument. Do not market end-of-day Indian exchange data as intraday live pricing.

Choose one valuation source for an account and observation time. A manually entered whole-account value and constituent holdings covering that same account must not be added together. Make the active valuation basis visible. Use the latest eligible observation at or before the requested time and keep historical calculations reproducible.

Build a flow-adjusted investment index from observations and contributions. Use linked subperiod returns where the necessary valuation evidence exists. A deposit changes invested capital. A change in price changes performance. Apply a single documented convention for the timing of same-day flows. Handle splits and distributions consistently with the provider’s price-adjustment mode. When the observations cannot support a defensible return, show the last known value and mark the return component unavailable.

Batch and cache requests for instruments shared across profiles. Send the provider only the instrument and pricing information needed for the request. Keep account names, personal identities, positions, and private balances in FinGrow. On a provider timeout, quota limit, missing entitlement, or unsupported instrument, keep recorded valuations and offline editing functional. Show the last successful valuation date. Test the adapter with deterministic fixtures and separately report whether a real entitled request was verified.

## 8. Recalculate at the right moment

Drive the interface from committed profile state. After a successful local save, update all affected views from the same revision. Target **under 100 milliseconds from local commit to the updated assessment and visible status** on representative device hardware and a documented realistic fixture. Measure this separately from network and artwork animation time.

Reassess after relevant transaction changes, balance changes, transfers, bill edits, payments, limit changes, holdings changes, valuations, eligible price updates, sync reconciliation, conflict resolution, and profile changes. Recheck when the profile’s calendar day changes and when a suspended application resumes.

Typing an unfinished amount, cancelling a form, changing a chart period, or opening a document should leave the financial assessment alone. An annual chart filter must not quietly change the 90-day health model. Recompute changed inputs efficiently. Avoid repeated full-history scans on unrelated React renders and avoid requesting the backend on every keystroke.

A failed local write must leave the form recoverable and the prior financial state intact. If a server rejects an offline operation, preserve the user’s input, explain the conflict or validation error, and recompute from the reconciled state. Display local-save status and remote-sync status separately.

## 9. Implement real offline use on web and desktop

An **enrolled device** is a device on which the user has completed authenticated online setup for that cloud profile and established protected local access. A returning user can unlock and edit the enrolled profile offline. A new device opening a connected profile for the first time needs an online sign-in and initial download.

For the **web app**, provide a versioned offline application shell, bundled artwork, and required local fonts. Keep public shell assets in the ordinary application cache. Store private profile records, pending operations, and selected document bytes in protected per-user local storage. Use the project’s existing encrypted-vault architecture where compatible. A generic offline cache must never replay one signed-in user’s server-rendered page, API response, or document into another user’s session.

For the **desktop app**, preserve the existing encrypted local vault, inactivity locking, serialized mutation handling, and locked startup. Add the connected-profile workflow alongside the existing local mode. Ensure assets and offline screens load from the actual packaged distribution, including after a complete application restart.

For **existing desktop vaults**, provide an explicit linking flow:

1. Unlock the existing local vault.
2. Sign in to and verify the intended FinGrow cloud account through the app-user authentication system.
3. Show the local profiles the owner may connect and the cloud destination for each.
4. Show what will be uploaded, including pending private files. Let the owner select the profiles to connect.
5. Assign stable mappings for local and cloud records while preserving existing relationships.
6. Checkpoint progress so an interrupted initial transfer resumes safely.
7. Verify counts and representative balances after linking, then enable ordinary sync for the selected profiles.

Matching email addresses alone does not establish ownership of both vaults. Preserve local-only use for vaults the owner has not linked. Do not silently upload private documents or reinterpret a local master password as a cloud credential.

On lock or sign-out, clear sensitive in-memory records, active artwork, explanations, open document previews, and temporary object URLs. Seal pending local changes to their original account so they can survive a restart and resume after the correct user unlocks. Never send one user’s pending queue using a different user’s session.

## 10. Synchronize the whole profile reliably

Use an authenticated server revision or equivalent change cursor for connected data. The web client and desktop client must reconcile with the same authoritative records. Browsers and devices must have genuinely independent local storage in verification.

**Local save.** Create a stable operation ID. Write the local financial mutation and its pending sync operation atomically. Update the UI when that transaction commits. One click, a double click, a network retry, and a restart must not turn one payment into multiple payments.

**Opening a profile.** Render the unlocked cached profile immediately, show its last successful sync time, then check for remote changes. Reconcile pending local edits with the returned revision. On a first download, retrieve a complete, consistent snapshot before declaring it ready.

**Sending and acknowledging.** Validate ownership, profile membership, submitted fields, references, currency, and expected record versions on the server. Persist the financial operation, its balance effects, and its idempotency receipt in one transaction. A lost acknowledgement must be safe to retry. Remove a pending operation only after its acknowledgement is recorded locally.

**Concurrent changes.** Merge independent new transactions using their unique identities. Apply transfers atomically to both accounts. Protect balance updates against two devices writing from the same old balance. For conflicting replacements of the same bill, valuation, or editable record, retain both values and present enough detail to choose. Include the field, amount or value, effective date, and device or revision where available. Reassess after resolution.

**Deletes and exclusions.** Propagate authorized deletions and archive state through the sync protocol so an old device cannot resurrect a deleted record on reconnect. Keep historical financial effects according to the domain rules. An archived account may still contribute historical transactions inside a reporting window.

**Ownership and scope.** Sync account-level preferences at their actual ownership scope. Keep device-specific choices, especially offline file pins and local enrollment, independent on each device. Preserve profile isolation for personal, household, and business data. Shared expense groups retain their existing authorization semantics.

**When to sync.** On open, unlock, foreground, reconnect, explicit refresh, and after accepted local operations, schedule reconciliation for the correct account and profile. Coalesce overlapping work, retry transient failures with backoff, and ignore obsolete responses after a profile switch or logout. A connection indicator alone is insufficient evidence that the server accepted an edit.

**Completeness.** Inspect existing query limits. The current web loader caps some account, card, profile, and other reads before the client filters by profile. Page through authorized records or use a consistent profile-scoped aggregate. A user with more accounts or cards than one response page must receive the same assessment on web and desktop.

Use concise UI states such as **Saved on this device**, **3 changes pending**, **Syncing**, **Synced at 14:32**, and **Review conflict**. Show persistent recovery actions only where the user has something to resolve.

## 11. Handle private documents separately from financial rows

Sync document metadata for every authorized connected profile. An enrolled device should show the document list, names, categories, and availability even when the file bytes have not been downloaded.

Let the user choose **Keep available offline** per document and per device. Encrypt pinned contents locally. Keep unpinned files available through authenticated download when online. If opened offline without a local copy, explain that the document needs a connection for its first download.

An offline upload must preserve both the encrypted file and its pending metadata through reload and restart. Upload and verify the file before marking the document fully synced. Handle interrupted transfers, retries, duplicate acknowledgements, insufficient local storage, file replacement, and deletion. A metadata acknowledgement alone is insufficient proof of file delivery.

Preserve existing private file validation and access controls. Revoke temporary preview URLs on close, lock, sign-out, or user switch. Keep cached file bytes associated with the correct user, profile, document identity, and version.

## 12. Respect the production platform and existing users

Use Payload for durable application records, ownership, and access rules. Use the Next.js server runtime for secret-backed integrations and authenticated sync operations. Preserve the generated ID types. Local desktop IDs and cloud IDs may use different representations, so maintain explicit identity mapping.

For user-facing Payload Local API calls, pass the authenticated app user and set `overrideAccess: false`. Protect server-owned fields at the collection or field boundary. Validate relationship eligibility there as well as in the UI. Use the `users` collection for app identities and retain `admins` for CMS access.

Keep the sanctioned Figma configuration and platform-owned database, storage, and secrets. Do not introduce substitute database adapters, hardcoded secrets, custom Payload Admin login, or raw migration scripts. Follow the project’s own data tooling for authorized content changes. Do not write demonstration financial records into real user profiles.

Preserve legacy meaning. Missing limits, missing statement amounts, absent valuations, and unknown coverage must remain distinguishable from real zeros. Introduce optional fields or additive collections where they allow existing records to continue working. If an old record cannot establish a new financial fact, expose that uncertainty in the assessment.

For desktop cloud connectivity, scope native networking and the Tauri content policy to the specific required backend origin and capabilities. Keep provider secrets on the server. Use the existing trusted authentication paths or a vetted integration compatible with them. Never embed privileged backend credentials in the packaged executable.

Follow the repository’s Server Action contract. Return serializable results, display structured field-level errors, and use the appropriate client refresh after success. Keep authenticated financial responses private. Fixed public pages should retain the delivery behavior required by the project.

## 13. Verify these financial examples exactly

Use deterministic fixtures with explicit profile, currency, time zone, observation dates, and assessment time. Keep them in the test or development environment.

| Scenario | Expected result |
|---|---|
| Score boundaries | A final rounded score of 39 is red, 40 is blue, 69 is blue, and 70 is green. |
| Representative steady profile | A 10% retained-income rate, one month of cash reserves, net worth of at least one month’s spending, 50% credit utilization, fully covered upcoming dues, flat investment return, and 10% drawdown produce **56/100**. |
| Overdue safeguard | ₹60,000 verified overdue and ₹45,000 accessible cash produce red with a **₹15,000 shortfall**, even when investments gained. |
| Safeguard clears | Adding ₹20,000 of accessible income to that example removes the overdue override. The recalculated score determines the resulting band. |
| Investment contribution | A ₹1,00,000 portfolio plus a ₹50,000 contribution closing at ₹1,50,000 has **zero investment gain** from that movement. With flat prices throughout, drawdown is zero. |
| Internal transfer | Moving ₹20,000 between two accessible accounts preserves total cash, net worth, income, spending, and health. |
| Partial card payment | Paying ₹5,000 toward an already-recorded ₹20,000 liability leaves ₹15,000 outstanding. Cash falls by ₹5,000. Spending is not booked a second time. |
| Missing history | A new profile with balances and a few days of entries shows **Building history**. It can still show a verified overdue shortfall when the necessary evidence exists. |
| Missing inputs | Unknown credit limit, missing valuation history, unavailable FX, and zero income with known expenses each follow their documented rule. The calculation produces no `NaN`, infinity, or invented zero. |
| Date rollover | A bill due today becomes overdue on the next profile-calendar day if still unpaid. An offline transaction saved before midnight retains that effective date after tomorrow’s sync. |
| Corrected or future entry | A backdated correction updates the affected window. A transaction dated after the assessment instant cannot influence the present score. |
| Large profile | A profile exceeding the current query caps yields the same totals and score as a complete independent calculation. |

## 14. Verify the product through normal user actions

Use the real UI for the following journeys. Record the expected and observed result, runtime, viewport, and any limitation.

1. **Appearance across the app.** Open each of the seven signed-in destinations in all three states. Inspect ordinary, selected, hover, focus, empty, error, and dialog states. Check the actual image, selected chart color, emphasized amounts, and active navigation.
2. **Financially triggered artwork.** Start in blue. Save an expense that moves the active profile to red. Confirm the amount, explanation, root palette, red glass, and ledger row update together. Recover the profile through ordinary financial activity and confirm the correct returning scene. No manual theme selector is needed.
3. **Artwork fidelity.** Verify the three production source assets against the approved fingerprints. Open each full-frame viewer and inspect the glass, backdrop, floor reflection, and image dimensions. Check offline in the packaged desktop build.
4. **Independent clients.** Use two browser profiles with independent storage, then a web client and a packaged desktop client. Open the same connected account. Make a change on A, verify server acknowledgement, then open or refresh B and confirm the same records, score, reasons, and scene.
5. **Offline restart.** Enroll A, disconnect the network, save multiple operations, close the app completely, reopen it offline, unlock, and verify the records and pending queue. Reconnect, sync, and confirm B converges without duplicate financial effects.
6. **First use offline.** Open a previously unenrolled device offline. Confirm it explains the first online setup requirement and reveals no other user’s data.
7. **Concurrency.** Have both devices post separate transactions against the same account. Then have both replace the same bill or valuation while offline. Verify both legitimate transactions survive and a conflicting replacement is visible and recoverable.
8. **Interrupted writes and acknowledgements.** Interrupt a transfer, file upload, initial profile download, and acknowledgement. Retry each. Totals, document availability, and sync status must remain truthful.
9. **Link an existing vault.** Verify local-only use, explicit cloud sign-in, profile selection, interrupted linking, resume, and post-link balances and relationships. Include two unrelated users with the same local email identifier in the test design.
10. **Privacy and isolation.** Switch profiles during sync, lock during a write, hide values, sign out, then sign in as a different user. Check amounts, artwork, accessible text, queued edits, downloads, and document previews for accidental carryover.
11. **Offline documents.** Pin a document on A and leave it unpinned on B. Open both offline. Add an offline upload on A, restart, reconnect, and verify complete delivery and authorization on B.
12. **Market-data behavior.** Test a valid quote, delayed quote, market closure, manual valuation, provider outage, missing entitlement, stale cached value, and ambiguous ticker. Check that the displayed source and timestamp explain what the user sees.
13. **Responsive and accessible use.** Check web at approximately 390 × 844, 820px wide, and 1440px wide. Check desktop at its normal 1280 × 820 window and its 960 × 640 minimum. Verify keyboard navigation, focus return, touch targets, reduced motion, ambient lighting off, zoom, readable chart labels, and contrast at the brightest point of the lighting.
14. **Production delivery.** Run the relevant typecheck, build the desktop assets, exercise the packaged app, and run `figma make verify-deploy` in the proper Make environment. Inspect the production route table and visit the generated public routes. Verify actual artwork dimensions and successful loading in the relevant views. Report any platform check that could not run and what evidence remains outstanding.

## 15. Deliver the implementation in reviewable stages

First establish the shared financial model and its fixtures. Then connect the production workspace and approved art to that assessment. Add durable inputs and mutation handling, implement protected offline storage and real sync, connect market valuations, and finish by exercising the complete web and desktop journeys. Stage the work so someone can review the visual changes and independently verify the financial and synchronization behavior.

At handoff, provide:

- A concise summary of what shipped on web and desktop.
- The relevant changed source, asset, schema, and packaging paths.
- Screenshots of all three portfolio states, including the ruby-red full scene, plus a phone and desktop view.
- A worked example showing a recorded change, the old and new assessment, and why the palette changed.
- Evidence from two genuinely independent clients syncing a real connected profile.
- Evidence that offline edits survive restart and that replaying a request does not duplicate money movements.
- The behavior of existing local-only vaults and the exact steps for explicit linking.
- The configured market-data capability, the update frequency actually verified, and any missing external entitlement.
- Production and desktop verification results, with any outstanding limitation stated plainly.

The acceptance demonstration is straightforward: **open a saved profile offline, record a financial change, see the correct full-scene glass artwork immediately, restart without losing the edit, reconnect, and open the same profile on a second device to see the same financial position and its explanation.**