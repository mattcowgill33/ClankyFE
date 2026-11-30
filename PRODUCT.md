# Product

<!-- impeccable:product-schema 1 -->

## Platform

web

## Users
One person on their own Windows PCs: from the couch with a controller and at the desk with a keyboard and mouse. The job is "get to the app, folder or link I want in a second or two, and glance at how the PC is doing."

## Product Purpose
ClankyFE (shown as "Desk") is a personal fullscreen launcher for Windows. It is summoned from the desktop by a hotkey (Win+Alt+Space), a hot corner, or the controller. It opens desktop apps grouped into categories that mirror the real desktop icon columns, plus link folders and Start-menu search. A second-screen dashboard shows PC stats, now playing, and Claude usage. Success: launching anything feels instant and calm, the same from a controller as from a mouse.

## Operating Context
- Any monitor setup: the main screen gets the launcher; a second screen, if there is one, gets the dashboard (it can be turned off).
- Inputs: XInput controller (Xbox-style pads, or others via Steam Input), keyboard, mouse and wheel. Every screen must work with all three.
- Lives hidden in the background and is shown and hidden many times a day; it must stay light while hidden.
- Runs in pywebview (WebView2) as frameless fullscreen windows; UI is static HTML/CSS/JS in `ui/` with a Python `js_api` backend.

## Capabilities and Constraints
- Home carousel, category carousels, search over Start-menu apps, open-windows dock, quick menu (volume, output device, UI sounds, power), Organize desktop editor (drag apps between categories, add from Start menu, remove to Recycle Bin), Link folders editor, idle ambient mode, on-screen keyboard for controller.
- Generic product: nothing user-specific in the repo; per-PC config.json created from config.default.json. Distributed as a per-user installer (GitHub Releases).
- No network-loaded assets; everything ships locally.

## Brand Commitments
Name "Desk" in the UI, ClankyFE as the product and installer name. Direction: dark, minimal, spacey console feel, not too much at once; no Rainmeter-style widget clutter.

## Evidence on Hand
The existing UI in `ui/` (index.html, dash.html, bg.js, link.svg, sheets.svg) and icons generated per PC into `ui/icons/`. No screenshots or goldens committed.

## Product Principles
1. Instant and calm: summon, pick, launch; motion explains, never delays.
2. Controller first-class: every action reachable and legible from the couch.
3. Quiet when idle: hidden costs almost nothing; ambient mode is restful.
4. The desktop is the source of truth: categories follow the real desktop.

## Accessibility & Inclusion
Readable at couch distance; clear focus state for controller and keyboard navigation; respect reduced motion.
