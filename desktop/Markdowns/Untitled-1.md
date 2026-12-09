
# FinGrow whole-app adaptive design implementation prompt

**Suggested filename**  
`G:\FinGrow-Source\Markdowns\FinGrow-Whole-App-Adaptive-Design-Prompt.md`

**Delivery note**  
This is the complete Markdown prompt for your implementation agent. Saving the file is pending because this chat is in Plan Mode.

---

## 1. Implementation objective

Work in `G:\FinGrow-Source`.

Complete the approved Executive Glass design across the entire FinGrow application, including its packaged Tauri desktop application.

The current implementation applies much of the approved design to Overview. Extend that visual quality to every application section, subview, form, dialog, drawer, menu, notification, loading state, and error state.

The entire authenticated workspace must derive its visual theme from one assessment of the active profile’s financial position.

The required experiences are:

- A financially strong profile produces the approved green theme and intact green glass artwork.
- An average profile produces the approved blue theme and cracked blue glass artwork.
- A profile under financial pressure produces the approved red theme and shattered ruby-red glass artwork.
- Every visible application surface uses the same active theme.
- A committed financial change updates the shared assessment and all affected visual surfaces while the user stays on their current page.
- The installed Tauri application displays the same design, typography, artwork, and theme behavior as the corresponding web experience.

Use the approved reference at `G:\FinGrow-Source\preview-executive-glass.html`. Read the earlier specification at `G:\FinGrow-Source\Markdowns\The UI implementation.md` for existing product requirements.

This follow-up establishes the implementation details and acceptance criteria for consistent design throughout the application.

## 2. Decisions established for this work

Apply these decisions consistently.

| Area | Decision |
|---|---|
| Visual direction | Use the approved light Executive Glass presentation, with translucent surfaces, restrained reflected light, serif headings, and precise financial typography. |
| Theme authority | One assessment for the active authorized profile determines the theme of the entire workspace. |
| Theme selection | Automatic financial assessment controls the palette. |
| Navigation | Retain the seven existing application sections and their working entry points. |
| Page design | Give each section a layout suited to its task while using shared typography, spacing, surfaces, controls, and lighting. |
| Artwork placement | Place the complete sculpture scene in Overview and its enlarged viewer. Carry the adaptive palette and glass atmosphere through every other section. |
| Financial rules | Reuse the shared assessment engine and its established scoring model. |
| Profile switching | Change the assessment, theme, explanations, and artwork together when the active profile changes. |
| Privacy | Apply a neutral blue presentation and conceal financial verdicts, financial visualizations, and health artwork when privacy masking is active. |
| Startup and authentication | Use the neutral blue design until an authorized profile snapshot is available. |
| Ambient lighting | Use one shared setting and one persistent ambient background for the application shell. |
| Motion | Use a coordinated 550 ms palette and artwork transition for financial band changes, with immediate updates for reduced motion, privacy, locking, and profile changes. |
| Desktop assets | Package artwork and fonts locally for offline Tauri startup. |
| Component architecture | Introduce shared theme and presentation components while keeping financial action wiring compatible with the existing desktop build. |
| Completion | Require functional, visual, accessibility, and packaged-desktop verification across the complete application. |

“Universal” means that every application surface presenting the active profile derives its theme from the same source. Different profiles can have different financial states.

When another device supplies updated records through a functioning synchronization mechanism, the receiving application must reassess those records through the same engine.

## 3. Repository findings to address

The following findings come from source inspection on 18 November 2026. Recheck the current files before editing because another agent may have made subsequent changes.

### 3.1 The application sections share a large client component

`G:\FinGrow-Source\src\app\(frontend)\FinGrowApp.tsx` currently contains:

- `Dashboard`
- `MoneyPage`
- `CardsPage`
- `GrowPage`
- `DocumentsPage`
- `InsightsPage`
- `SettingsPage`
- Shared forms and dialogs
- Notifications
- Profile switching
- Authentication presentation
- The Tauri window bar
- Assessment-to-theme wiring

The main sections are selected through client state. Implement theme coverage through this actual navigation structure.

### 3.2 A broad selector breaks inherited theme variables

The stylesheet currently includes this selector:

```css
html[data-health="neutral"],
[data-health="neutral"],
:not([data-health])
```

The final selector matches ordinary descendants throughout the application. It assigns neutral variables directly to those descendants, overriding the values they would otherwise inherit from a green or red ancestor.

Similar broad fallback selectors also affect artwork visibility.

Replace these selectors with explicitly scoped defaults on the application theme root. Ordinary descendants must inherit the selected palette.

### 3.3 Several styling generations compete

`G:\FinGrow-Source\src\app\(frontend)\styles.css` contains approximately 9,800 lines, including:

- Early application styles
- Later `fg-*` styles
- Fixed blue brand variables
- A subsequent redesign layer
- Ambient glass overrides
- Executive Glass theme definitions
- Repeated component selectors
- Numerous `!important` declarations
- Fixed colors in individual feature layouts

Consolidate the active declarations as components are migrated. Resolve the source of conflicting declarations so computed styles follow the shared tokens.

### 3.4 Assessment hooks follow conditional returns

`FinGrowApp` currently returns early for the introduction and authentication screens before reaching assessment-related hooks.

Move this logic into a consistently mounted authenticated component, with its hooks at the component’s top level. Verify introduction, authentication, unlocking, locking, and logout transitions. React requires hooks to execute in a consistent order. [React Rules of Hooks](https://react.dev/reference/rules/rules-of-hooks)

### 3.5 The desktop build needs coordinated changes

`G:\FinGrow-Source\scripts\build-desktop.mjs` currently:

- Bundles `src/desktop-entry.tsx` with esbuild.
- Replaces the main application’s `./actions` import with desktop actions.
- Aliases `next/navigation` to the desktop router shim.
- Restricts Tailwind scanning to two explicit source files.
- Copies top-level public files.
- Generates `out/`.
- Mirrors that bundle into `public/desktop/`.

Shared components introduced by this work must be included in Tailwind scanning. Nested font directories must be copied deliberately.

### 3.6 The approved artwork already exists

These three files match the approved preview artwork:

| State | Existing file | SHA-256 |
|---|---|---|
| Strong | `G:\FinGrow-Source\public\portfolio-art-strong.webp` | `61d4a062d7be1dc8973ed0fd601ff29366e1a7c802377fb5aeba40fdc258b5d3` |
| Steady | `G:\FinGrow-Source\public\portfolio-art-steady.webp` | `9d96893755c3e51926cfde760010d82b97640bfd9f30a6ce2141fce925f8f395` |
| Under pressure | `G:\FinGrow-Source\public\portfolio-art-under-pressure.webp` | `91016cf1be97bafdb65bf3bfb49c9fea6990612754640859000511b19f0c01d4` |

Use these complete scenes.

### 3.7 Existing verification has limits

During this planning pass:

- `pnpm typecheck` passed.
- The existing assessment test script completed successfully.
- Its score-boundary section printed a success message without executing boundary assertions.
- The approved HTML preview was visually inspected.
- The application at `http://localhost:3000` was unavailable, so current application runtime behavior remains unverified.

Use this as the starting baseline. Establish additional tests for the actual defects addressed here.

### 3.8 Connection labels need truthful state

The inspected desktop cloud-link and synchronization actions include placeholder behavior. One synchronization action returns acknowledgements without performing a remote exchange.

Bind connection labels to verified runtime state. Treat remote synchronization as an existing capability requiring evidence before displaying successful cloud delivery.

## 4. Build one shared theme architecture

### 4.1 Separate session presentation from authenticated presentation

Use a small authenticated workspace boundary.

The outer application handles:

- Startup
- Introduction
- Authentication
- Locked state
- Availability of the authorized snapshot

The authenticated workspace handles:

- Active profile
- Profile-filtered records
- Shared assessment
- Shared visual theme
- Application navigation
- Feature screens
- Profile-specific overlays

Keep hooks unconditional within each component.

### 4.2 Establish one shared theme provider

Create a `PortfolioThemeProvider` and a corresponding `usePortfolioTheme` hook.

The provider should expose a small read-only view of the current presentation state:

```ts
type PortfolioVisualTheme = 'good' | 'neutral' | 'bad'

type PortfolioThemeState = {
  profileId: string | number | null
  assessment: PortfolioAssessment | null
  visualTheme: PortfolioVisualTheme
  isPrivate: boolean
  ambientEnabled: boolean
  reducedMotion: boolean
}
```

Reuse the existing `PortfolioAssessment` type.

Compute the assessment once in the authenticated workspace or its dedicated assessment hook. Pass the result into the provider.

Feature pages consume the result when they need financial status, explanations, or artwork. Ordinary visual components inherit CSS variables.

### 4.3 Use one application theme root

Render a single root around the authenticated window shell:

```tsx
<div
  className="fg-window-shell fg-theme-root"
  data-health={visualTheme}
  data-private={isPrivate ? 'true' : 'false'}
  data-ambient={ambientEnabled ? 'on' : 'off'}
>
  {/* Ambient background, title bar, navigation, content and overlays */}
</div>
```

Use the existing `good`, `neutral`, and `bad` identifiers to maintain compatibility with the assessment and artwork.

Declare theme defaults on `.fg-theme-root`. Apply palette overrides through its `data-health` attribute.

Remove competing page-level theme ownership. The title bar, charts, and dialogs must receive their appearance from the root.

### 4.4 Keep overlays inside the theme boundary

Place an overlay host inside the shared theme root.

All portaled application overlays must target that host, including:

- Dialogs
- Drawers
- Menus
- Tooltips
- Toasts
- The artwork viewer
- Financial-status explanations

Keep the overlay host outside scroll containers and transformed decorative layers.

Use a documented stacking order:

| Layer | Order |
|---|---:|
| Ambient decoration | 0 |
| Main application content | 10 |
| Sticky navigation and top bar | 20 |
| Menus and popovers | 30 |
| Dialogs and drawers | 50 |
| Toasts | 60 |

Native operating-system file pickers and system dialogs follow operating-system presentation. Theme their surrounding application controls and preview surfaces.

### 4.5 Keep feature actions compatible with Tauri

For this pass, retain financial action imports in the existing application module.

Shared presentation components should receive callbacks, values, and children through props. This keeps the current desktop action replacement boundary explicit while the visual structure is improved.

Any later relocation of action imports must be accompanied by a corresponding desktop resolver change and a bundle check.

## 5. Define the complete palette system

### 5.1 Preserve the approved palette anchors

| Palette | Exact colors |
|---|---|
| Strong green | `#2E6F40`, `#CFFFDC`, `#68BA7F`, `#253D2C` |
| Steady blue | `#6D8196`, `#ADD8E6`, `#FFFAFA`, `#000080` |
| Under-pressure red | `#CD1C18`, `#FFA896`, `#9B1313`, `#38000A` |

Use these colors as the source palette. Derive supporting surface colors, readable text colors, and translucent borders centrally.

### 5.2 Establish semantic roles

Use one consistent token namespace, such as `--fg-*`.

Cover all of these roles:

| Token family | Required roles |
|---|---|
| Canvas | Main background, background wash |
| Surfaces | Glass panel, elevated panel, input, inset region, hover, selected |
| Text | Primary, secondary, muted, inverse, link |
| Borders | Subtle divider, control boundary, emphasized boundary |
| Actions | Primary, primary hover, secondary, disabled |
| Navigation | Default, hover, selected background, selected foreground |
| Focus | Focus ring and offset background |
| Charts | Primary series, secondary series, selected series, grid, axis, tooltip |
| Artwork | Backdrop, shade, highlight |
| Atmosphere | Light pool, caustic, reflected edge |
| Effects | Panel shadow, elevated shadow, scrim |
| Status | Positive, warning, destructive, information |

Define aliases on the same theme boundary that owns their underlying values.

### 5.3 Use these principal mappings

| Role | Blue | Green | Red |
|---|---|---|---|
| Main action | `#000080` | `#2E6F40` | `#9B1313` |
| Main text | Deep navy derived from the blue palette | `#253D2C` | `#38000A` |
| Soft illumination | `#ADD8E6` | `#CFFFDC` | `#FFA896` |
| Supporting emphasis | `#6D8196` | `#68BA7F` | `#CD1C18` |
| Dark feature surface | Deep navy | Deep pine | Oxblood |
| Page surface | Snow with blue reflections | Snow with mint reflections | Snow with peach reflections |

Keep the canvas predominantly light. Use deeper colors in selected controls, emphasis, artwork backgrounds, and substantial feature panels.

Give long-reading areas an almost-opaque surface so they stay readable throughout ambient animation.

### 5.4 Integrate tokens with Tailwind v4

Map semantic variables into Tailwind using the installed version’s supported theme syntax.

Use semantic utilities such as:

```tsx
className="bg-surface text-foreground border-divider"
```

Use complete, statically discoverable utility names.

Keep shared tokens, font declarations, global foundations, and ambient animation rules in the stylesheet. Use reusable React components and Tailwind utilities for ordinary layout and component presentation. Tailwind’s `@theme inline` supports utilities that reference other CSS variables. [Tailwind theme variables](https://tailwindcss.com/docs/theme)

### 5.5 Preserve the meaning of status information

A green portfolio can contain a failed upload. A red portfolio can contain a successful save.

Use dedicated status tokens, icons, and text for:

- Successful operations
- Errors
- Destructive actions
- Overdue payments
- Income and expenses
- Pending synchronization

Differentiate a normal action from a destructive action through label, icon, treatment, and placement.

Use signs and descriptive labels with financial values.

## 6. Apply a consistent visual structure

### 6.1 Typography

Use:

- Geist for navigation, controls, forms, tables, and ordinary text.
- Hedvig Letters Serif for display headings and selected prominent financial figures.
- Tabular numerals for balances, percentages, dates in dense tables, and aligned monetary columns.

Package the fonts locally with their required license files.

Use approximately:

| Element | Size |
|---|---|
| Main page heading | Responsive 30–46 px |
| Major financial figure | Responsive 40–64 px |
| Section heading | 22–28 px |
| Body and form text | 14–16 px |
| Supporting metadata | 12–13 px |
| Compact overline | 11–12 px |

Keep operational labels and financial values comfortably readable.

### 6.2 Spacing and geometry

Use a shared spacing scale based on 4 px increments.

Establish:

- Desktop sidebar near 214 px.
- Compact desktop sidebar near 184 px when necessary.
- Top bar near 64 px.
- Tauri title bar near 34 px.
- Content gutters using `clamp(20px, 3vw, 48px)`.
- Content maximum width near 1600 px.
- Major section spacing of 24–32 px.
- Panel padding of 20–24 px.
- Main panel radius of 18 px.
- Dialog radius of 22 px.
- Control radius of 10 px.
- Comfortable data rows near 48 px.
- Compact rows near 40 px.

Use shared density settings to adjust the relevant spacing consistently.

### 6.3 Shared components

Create and use a small set of presentation components:

- `PageHeader`
- `GlassPanel`
- `MetricCard`
- `Button`
- `IconButton`
- `FormField`
- `SegmentedTabs`
- `StatusBadge`
- `EmptyState`
- `Dialog`
- `Drawer`
- `Toast`
- `SensitiveValue`
- `PortfolioStatusControl`
- `PortfolioArtwork`

Each component must cover its actual states, including hover, focus, active, selected, disabled, pending, and error where applicable.

Avoid building abstractions that have only one use and add no meaningful consistency.

### 6.4 Shared navigation

Apply the same design to:

- Logo and brand mark
- Profile menu
- Sidebar links
- Selected-page indicator
- Bottom navigation actions
- Search
- Search results
- Privacy control
- Notifications control
- Ambient-light control
- Tauri title bar

Add one compact financial-status control to the shared top bar. It should open the existing explanation view from every authenticated section.

The Overview wealth panel can also show the score as part of its financial summary.

## 7. Complete each application section

### 7.1 Overview

Use the approved preview as the visual reference.

Include:

- Serif page heading
- Primary transaction action
- Wealth panel with complete active artwork
- Current financial status and explanation access
- Cash-flow panel
- Account summaries
- Recent activity
- Upcoming payment information where supported

Apply shared tokens to chart bars, axis labels, legends, grid lines, selected ranges, account icons, date tiles, and transaction rows.

Render legitimate empty and partial-data states.

### 7.2 Money — Accounts

Use the shared page header and a clear Add account action.

Present account cards with:

- Account name
- Institution
- Account type
- Relevant currency
- Current balance
- Masked account identifier
- Existing supported actions

Use a responsive card grid:

- Three columns on wide content areas.
- Two columns on medium content areas.
- One column when available width requires it.

Give each account card the same surface, border, radius, and typographic hierarchy.

Account-type icons may differ in shape while inheriting the active theme.

### 7.3 Money — Activity

Design the transaction ledger as a focused, readable panel.

Include:

- Shared tab navigation
- Existing filters
- Clear transaction labels
- Dates
- Account references
- Categories
- Signed, right-aligned amounts
- Existing actions

Maintain semantic table markup where a table is used.

Allow horizontal scrolling inside a bounded table container when necessary. Keep the application shell within the viewport.

Apply the active theme to selected filters, rows, focus indicators, and entry forms.

### 7.4 Money — Split expenses

Carry the same design through:

- Group switcher
- Group overview
- Member balances
- Expense list
- Category and time filters
- Settlement map
- Group details
- Create-group dialog
- Add-expense dialog
- Settlement dialog
- Deletion controls
- CSV-export feedback

Use one consistent financial presentation for amounts owed and receivable, with explicit labels.

Adapt the existing dark split summary to the active palette.

Keep the existing settlement calculations and action entry points connected while restructuring the presentation.

### 7.5 Cards & Bills

Create a cohesive card-management screen.

Each card presentation should include:

- Issuer and network
- Nickname
- Last four digits
- Outstanding balance
- Credit limit where meaningful
- Utilization
- Expiry
- Payment date where available

Use an active-palette gradient for the application’s card illustration.

Retain network identification and appropriate branding.

Style utilization tracks, progress fills, payment dates, and warning messages consistently. Unknown financial values must have an explicit unavailable presentation.

Apply the shared form treatment to Add card and every existing bill-related interaction.

### 7.6 Grow

Use a balanced layout for investment information and planning.

Include the existing:

- Investment valuation summary
- Return and drawdown information
- Valuation entry
- Freedom-plan summary
- Projection metrics
- Plan assumptions
- Planning empty state

Use the same panel materials and typography as Overview.

Present hypothetical projections with clear planning labels. Actual portfolio health must use recorded evidence passed to the shared assessment engine.

Show unavailable performance as unavailable. Display source and effective-date information when supplied by the actual data.

Bind market-source labels to a verified configuration and response.

### 7.7 Documents

Design Documents as a practical financial library.

Include:

- Shared page heading
- Add document action
- Category filters
- Document counts derived from actual records
- Activity list
- Renewal and expiry information
- Offline availability indicators
- Preview
- Download
- Deletion confirmation

Use the active palette for folder treatments, category selections, icons, row selection, and upload controls.

Carry the same theme into the preview frame, loading state, unavailable-file message, and action footer.

The content of uploaded images and PDFs retains its original appearance.

Use interface copy that describes verified behavior.

### 7.8 Insights

Use the shared heading and panel design for:

- Spending observations
- Category summaries
- Account and card observations
- Disabled-insights state
- Insufficient-data state
- Any displayed financial-status explanation

Feed portfolio verdicts from the shared assessment.

Maintain consistent chart styling and clear periods for spending summaries.

Any illustrative content must be visibly identified as such. Render real user observations from available records.

### 7.9 Settings

Organize the existing settings into clear groups:

1. Appearance and motion
2. Privacy and security
3. Notifications and insights
4. Density
5. Connectivity and storage

Include a read-only explanation that the interface palette follows the active profile’s financial assessment.

The ambient-light setting in Settings and the shared shell control must reflect the same value immediately.

Apply shared styling to switches, selects, buttons, descriptions, saving states, and feedback.

Cloud-link dialogs and their intermediate states must inherit the active theme and accurately represent connection progress.

### 7.10 Authentication, loading, and recovery

Use the neutral blue design for:

- Introduction
- Sign-in
- Vault creation
- Verification screens
- Locked state
- Desktop initialization
- Storage failure
- Web loading
- Frontend error
- Not-found presentation

Use shared typography, surfaces, spacing, and control treatments.

Use the installed Next.js documentation when editing error-boundary interfaces. The locally installed version documents a `retry` callback.

## 8. Make financial color updates universal

### 8.1 Keep the assessment deterministic

Reuse:

`G:\FinGrow-Source\src\lib\portfolio-assessment.ts`

Keep financial calculations independent of DOM state, animation, and CSS.

Preserve the established mapping:

| Assessment | Visual theme |
|---|---|
| Score 70–100 | Green |
| Score 40–69 | Blue |
| Score 0–39 | Red |
| Insufficient history | Blue with “Building history” |
| Verified overdue shortfall override | Red |

Apply threshold logic centrally.

### 8.2 Build the assessment input from the active profile

Pass the active profile’s available:

- Accounts
- Cards and liabilities
- Transactions
- Recorded investment evidence
- Base currency
- Time zone
- Coverage information
- Effective dates for relevant valuations and exchange rates

Respect unavailable data.

The existing call site currently supplies accounts, cards, and transactions. Inspect the real models and adapters before wiring additional evidence.

### 8.3 Recompute after authoritative changes

Recompute after committed changes affecting assessment inputs, including:

- Account creation or balance changes
- Income and expenses
- Transfers
- Card balances and payment information
- Investment valuation changes
- Relevant reconciled remote updates
- Profile switching
- Profile-calendar date changes
- Unlocking and restoring an authorized snapshot

Document uploads, navigation, search, and display filters should affect health only when they produce a genuine change to assessment inputs.

### 8.4 Follow committed storage state

On desktop, use the existing successful mutation notification and snapshot refresh.

The current desktop store publishes `fingrow:sync` after successful persistence. Use that as an invalidation signal and read the committed snapshot.

On web, preserve the existing successful action and refreshed-data flow.

Apply the resulting assessment to the provider once the authoritative snapshot changes.

An unsuccessful save must leave the displayed financial state consistent with stored records.

### 8.5 Support time-based changes

Maintain one shared clock for assessment timing.

Refresh the assessment clock:

- At least once per minute while the workspace is visible.
- When the window regains focus.
- When the document becomes visible.
- After unlock.
- After a committed financial update.

Use the profile’s established time zone for date-sensitive financial logic.

Share a consistent initial assessment instant between server-rendered output and client hydration.

### 8.6 Keep interaction state stable

Theme changes must preserve:

- Current section
- Current subtab
- Scroll position
- Keyboard focus
- Open ordinary dialogs
- Form drafts
- Filters
- Selected rows

Update root theme attributes and presentation state without remounting the application by financial band.

During profile switching, close profile-bound overlays and reconcile selected record IDs against the destination profile. Apply the destination profile’s theme directly.

## 9. Preserve the approved artwork exactly

Use the three existing 1200 × 800 WebP scenes.

The intended states are:

- **Strong** — intact green glass, emerald lighting, mint reflections.
- **Steady** — blue glass with visible fractures in the object.
- **Under pressure** — broken ruby-red glass with red lighting and reflection.

The image composition includes the sculpture, backdrop, and reflective floor.

Use the same selected asset in the Overview panel and full-size viewer.

Keep fracture effects confined to the approved artwork. Application panels retain their normal readable glass surfaces.

### Artwork transition behavior

- Preload the assets once per application session.
- Crossfade when a financial update changes the band.
- Use approximately 550 ms.
- Apply the updated status and numbers immediately.
- Let the most recent assessment take precedence during rapid updates.
- Show the correct destination scene directly on profile switching and unlocking.
- Display the destination immediately for reduced motion.
- Use a matching theme background if an asset fails to load.

At rest, exactly one scene must be visible.

The enlarged viewer must preserve the image’s aspect ratio and support Escape, keyboard navigation, focus containment, and focus return.

## 10. Implement shared ambient lighting

Mount one ambient background behind the application shell.

Use:

- A soft light pool
- Restrained curved reflected-light patterns
- Subtle edge illumination
- Palette-derived background washes

Derive the actual colors from the theme tokens.

Use slow transform and opacity animation, approximately 20–28 seconds per cycle.

Keep decorative layers:

- Outside the interaction path
- Hidden from assistive technology
- Behind content
- Within the viewport
- Free of layout-changing animation

Keep text-bearing surfaces sufficiently opaque.

Pause decorative animation while the application is hidden or minimized where visibility information is available.

Turning ambient lighting off must stop the decorative motion and suppress animated light accents while retaining the selected palette.

Respect `prefers-reduced-motion` automatically.

## 11. Apply privacy consistently

Calculate one effective privacy state from the existing preference and temporary hide control.

When privacy is active:

- Set the visible theme to neutral blue.
- Replace displayed sensitive amounts with masked content.
- Conceal financial verdicts and scores.
- Conceal health artwork.
- Conceal financial charts that reveal the hidden information.
- Remove sensitive status text from accessible labels, tooltips, and announcements.
- Close the full-artwork and health-explanation viewers.
- Apply the change immediately.

Render masked content explicitly. CSS blur alone leaves the underlying content available to selection and assistive technology.

Locking and signing out must immediately move the application into the neutral authentication presentation.

Derive the financial theme again from the authorized snapshot after unlocking.

Store ambient preferences using the existing appropriate preference mechanism. Treat the health band as derived financial information.

## 12. Complete the Tauri integration

### 12.1 Use the real desktop entry point

Verify the full chain:

```text
src/desktop-entry.tsx
    ↓
desktopStore snapshot
    ↓
FinGrowApp
    ↓
Authenticated workspace
    ↓
Shared assessment and theme provider
    ↓
Every page, overlay and window surface
```

`G:\FinGrow-Source\src-tauri\tauri.conf.json` currently uses `../out` as `frontendDist`.

Build and verify the assets that Tauri actually packages. Tauri’s configuration defines the frontend asset directory used by the desktop application. [Tauri configuration](https://v2.tauri.app/reference/config/)

### 12.2 Expand Tailwind source coverage

Update the explicit source registration so it includes all application presentation components and the desktop entry.

Ensure classes used only by a subpage, dialog, or startup screen appear in the desktop CSS.

Keep source coverage limited to the relevant source directories. Tailwind supports explicit registration through `@source`. [Tailwind source detection](https://tailwindcss.com/docs/detecting-classes-in-source-files)

### 12.3 Package nested assets deliberately

Include:

- The approved WebP scenes
- Local font files
- Font license files
- Existing required brand assets
- Existing authentication artwork where used

Copy the intended asset directories into the desktop output.

Exclude generated bundle directories from recursive public-asset copying to prevent the mirrored desktop bundle from copying into itself.

### 12.4 Resolve asset URLs for every runtime

Verify artwork and font URLs in:

- The normal Next.js application
- The `/desktop/index.html` mirror
- The packaged Tauri application

Use a small runtime-aware resolver for application-owned image URLs.

Resolve CSS font URLs correctly in both the web stylesheet and emitted desktop stylesheet.

Avoid machine-specific paths in runtime asset references.

### 12.5 Theme the custom window bar

Apply the shared theme to:

- Title-bar background
- Divider
- Title
- Brand indicator
- Minimize control
- Close control
- Hover and focus states

Preserve working native commands and drag regions.

Verify that clicking window controls invokes their actions and dragging the intended title-bar area moves the window.

Decorative layers must allow those interactions.

### 12.6 Verify desktop sizes and offline launch

Test at:

- 1280 × 820, the current default
- 960 × 640, the current minimum
- 1440 × 900
- Maximized window size
- Common Windows display scaling settings

Launch the packaged application offline.

Confirm that its design, fonts, artwork, navigation, and local financial updates work with the development server stopped.

## 13. Responsive behavior and accessibility

### Responsive behavior

Use the available content width to control layouts.

- Keep full navigation on desktop widths.
- Switch to the existing mobile navigation pattern when available CSS width becomes narrow.
- Stack the Overview wealth and cash-flow panels when their content would become compressed.
- Collapse account and card grids progressively.
- Wrap action groups without obscuring their labels.
- Keep dialogs inside the viewport with internal scrolling.
- Keep important close and submit controls reachable.
- Constrain wide tables to their own scroll containers.

Also verify the web presentation at 390 px and 768 px widths.

### Accessibility

Provide:

- Visible keyboard focus in all three palettes
- Accessible names for icon buttons
- Labels and associated errors for form controls
- Keyboard-operable tabs and menus
- Correct selected and expanded states
- Dialog focus management
- Textual financial status alongside color
- Reduced-motion behavior
- Usable layouts at 200% zoom
- A readable forced-colors presentation

Target at least 4.5:1 contrast for ordinary text and 3:1 for qualifying large text. Measure translucent surfaces against their composited backgrounds. [WCAG text contrast](https://www.w3.org/WAI/WCAG22/Understanding/contrast-minimum.html)

Ensure meaningful controls, focus indicators, and graphical information satisfy applicable 3:1 non-text contrast requirements. [WCAG non-text contrast](https://www.w3.org/WAI/WCAG22/Understanding/non-text-contrast.html)

Use appropriately contrasted outlines, labels, or patterns for pale chart series.

## 14. Implementation sequence

### Phase 1 — Establish the baseline

1. Read applicable repository instructions.
2. Inspect the current working tree and preserve existing user work.
3. Open the approved preview.
4. Inventory all seven sections and their secondary surfaces.
5. Record existing runtime and build failures.
6. Confirm artwork hashes.
7. Inspect the active assessment and mutation entry points.

### Phase 2 — Correct theme ownership

1. Introduce the authenticated workspace boundary.
2. Correct hook ordering.
3. Establish one assessment consumer and theme provider.
4. Create the shared application theme root.
5. Establish neutral startup and privacy behavior.
6. Remove the broad descendant fallback selectors.
7. Place overlays inside the theme boundary.

### Phase 3 — Establish shared presentation

1. Define semantic tokens for all palettes.
2. Map them to Tailwind.
3. Package and apply typography.
4. Implement the shared shell and window-bar treatment.
5. Create the reusable presentation components.
6. Consolidate conflicting styles as those components are migrated.
7. Update desktop source scanning.

### Phase 4 — Migrate all sections

Complete the sections in this order:

1. Overview
2. Money and all three subtabs
3. Cards & Bills
4. Grow
5. Documents
6. Insights
7. Settings
8. Authentication and recovery
9. Global overlays and notifications

Finish each section’s populated, empty, pending, and failure states before considering it visually complete.

### Phase 5 — Verify financial updates

1. Exercise committed edits through normal actions.
2. Confirm assessment changes while a secondary page is open.
3. Verify profile switching.
4. Verify date rollover and resume.
5. Verify privacy and locking.
6. Verify rapid changes and failed saves.
7. Verify actual reconciled updates where synchronization is operational.

### Phase 6 — Verify delivery

1. Run relevant tests and typechecking.
2. Build the desktop frontend.
3. Build the Tauri application.
4. Inspect and launch the packaged result.
5. Verify local assets and offline behavior.
6. Complete the page-by-theme review.
7. Run the applicable web delivery verification.
8. Record any remaining environmental limitations accurately.

## 15. Required verification matrix

### 15.1 Review every main section in every palette

| Section | Blue | Green | Red |
|---|---|---|---|
| Overview | Required | Required | Required |
| Money | Required | Required | Required |
| Cards & Bills | Required | Required | Required |
| Grow | Required | Required | Required |
| Documents | Required | Required | Required |
| Insights | Required | Required | Required |
| Settings | Required | Required | Required |

This produces 21 main-page visual checks.

For Money, inspect Accounts, Activity, and Split expenses separately.

Inspect the relevant secondary surfaces in each palette:

- Profile menu
- Search results
- Notifications
- Add account
- Add transaction
- Add card
- Split-group interactions
- Valuation entry
- Plan assumptions
- Document upload
- Document preview
- Destructive confirmation
- Cloud-link states
- Health explanation
- Artwork viewer
- Toasts
- Validation errors

Use disposable test profiles and records to exercise financial states.

### 15.2 Add targeted regression tests

Cover these concrete risks:

1. **Inherited theme variables**  
   A deeply nested button, field, panel, and dialog use the selected root palette.

2. **Artwork visibility**  
   Exactly one scene is visible after each transition settles.

3. **Hook ordering**  
   Introduction, sign-in, unlock, lock, and logout complete without hook-order errors.

4. **Score boundaries**  
   Assert actual outputs for 39, 40, 69, and 70.

5. **Secondary-page update**  
   A financial save changes the theme while Money or another secondary section is open.

6. **Cross-page consistency**  
   Navigating through all seven sections retains the same active profile theme.

7. **Overlay inheritance**  
   An open dialog adopts a new theme without losing its draft or focus.

8. **Profile switching**  
   Profiles with different financial states display their own assessment and theme.

9. **Privacy**  
   Masking conceals amounts, verdicts, artwork, chart information, and sensitive accessible text.

10. **Date rollover**  
    A date-sensitive assessment updates while the application remains open.

11. **Failed save**  
    A rejected mutation does not produce a false financial theme change.

12. **Rapid updates**  
    The latest committed assessment wins during an ongoing transition.

13. **Reduced motion**  
    Theme changes complete without decorative animation.

14. **Desktop packaging**  
    Extracted components retain their styles and all required assets load offline.

### 15.3 Check computed styles

Inspect representative elements from each section.

Verify:

- Background
- Text color
- Border
- Focus ring
- Selected navigation
- Input styling
- Chart fill and stroke
- Dialog background
- Tooltip
- Toast
- Window bar

Search remaining hardcoded colors and review their purpose. Distinguish palette-owned decoration from deliberate semantic status colors and embedded document content.

### 15.4 Run the relevant commands

Use the project-managed toolchain.

```text
pnpm typecheck
node scripts/test-portfolio-assessment.mjs
pnpm build:desktop
pnpm exec tauri build
```

Run the icon check if its assumptions still match the final component structure.

For web delivery, follow the project’s managed build workflow and run `figma make verify-deploy` in the appropriate environment. Inspect the generated route table and visit the requested public routes.

Keep authenticated output private and account-aware. Apply static generation appropriately to fixed public shells.

If a required environment or tool is unavailable, record the exact check that remains unverified.

## 16. Completion criteria

The work is complete when all of the following are demonstrated:

- Every application section follows the approved Executive Glass design.
- All three palettes work throughout the application.
- One active-profile assessment controls the visible financial theme.
- Secondary pages update after relevant committed financial changes.
- Forms, dialogs, drawers, menus, notifications, and toasts inherit the theme.
- The Tauri title bar follows the active palette.
- Startup and authentication use the neutral design.
- Privacy and locking conceal financial state immediately.
- The approved artwork remains visually faithful.
- At rest, exactly one artwork scene is visible.
- Ambient lighting is consistent and controllable.
- Charts and financial information remain readable.
- Existing financial interactions remain connected to their working actions.
- Local assets load in the packaged desktop application offline.
- The application works at its default and minimum desktop sizes.
- Typechecking and relevant regression checks pass.
- Visual verification covers every page in every palette.
- Remaining environmental limitations are disclosed with specific evidence.

## 17. Required implementation report

At delivery, provide:

- A concise description of the shared theme architecture.
- A list of completed sections and secondary surfaces.
- Screenshots demonstrating the three palettes across multiple pages.
- Evidence that a financial change updates the theme from a secondary page.
- The typecheck, regression-test, and build results.
- The path to the produced Tauri build.
- Results of offline artwork and font checks.
- Any remaining unverified runtime or synchronization behavior.

Keep the implementation report tied to observed behavior and completed checks.

