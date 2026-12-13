# Design

**Approved mockups are the source of truth for every screen.** Brad approved them on Dec 12, 2026. The living canvas is
[Derps v1 key screens](https://claude.ai/artifact/3b98yBdmxtHMeiWgiZwaAY). `mockups/` holds a copy of
each artboard's HTML (390×844 phone frames; the portal is 1440×900) for reference while building.

| Artboard | Screens |
|---|---|
| Welcome | S-01 |
| AddPet | S-05 (multiple pets supported) |
| VerifyID | S-06 |
| Main | S-10 Packs home |
| PackDetail | S-12 |
| PackWalk | S-14, S-15 |
| Deck | S-22 (swipe right/left, one-time hint) |
| Match | S-24 (falling treats celebration, reduced-motion variant) |
| Chat | S-31, S-33 meetup card |
| Me | S-40 |
| Portal | P-02 report queue |

## Logo and mascot

Decided Dec 13, 2026 ([logo concepts](https://claude.ai/artifact/E9yXiGfENLapmAY9NfR5Cw), [app images](https://claude.ai/artifact/QVEhTqBxRiDfSpqL8MvXio)):

- **Logo and app icon: the boop bubble.** A paw print whose main pad is a chat bubble, in Pacific
  `#20B2AA`, next to the lowercase "derps" wordmark in Bagel Fat One. Files in `brand/logo/`:
  `logo-mark.svg` (Pacific mark), `logo-mark-white.svg`, `play-store-icon` (512×512),
  `adaptive-foreground` (Android adaptive icon foreground, 108dp canvas, mark inside the 66dp safe
  zone; background colour Pacific), `notification-icon` (white-only small icon).
- **In-app mascot: the cartoon mutt.** The mutt badge character (thick Night Plum outlines, one eye
  bigger than the other, tongue out) appears in illustrations, never as the logo. Files in
  `brand/mascot/`:

| File | Use |
|---|---|
| `mutt-welcome.svg` | Welcome (S-01) |
| `mutt-location.svg` | Location ask (S-02) |
| `mutt-verify.svg` | Verify ID (S-06) |
| `mutt-packs-empty.svg` | No Packs yet (S-10, S-11) |
| `mutt-deck-empty.svg` | Deck is empty (S-22) |
| `mutt-match.svg` | Match moment (S-24), with the cat |
| `mutt-offline.svg` | Offline state |
| `mutt-notify.svg` | Notifications permission ask |
| `mutt-oops.svg` | Error state |
| `mutt-not-here.svg` | Outside Ventura County |

Illustrations are decorative: give them an empty accessibility label when the screen's text already
says the same thing.

## Brand tokens

Fonts: **Bagel Fat One** (display) and **DM Sans** (body).

| Token | Hex | Notes |
|---|---|---|
| Night Plum | `#2B1D3A` | Primary text, dark surfaces |
| Beach Sand | `#FFF3DF` | Background |
| Marigold | `#F5B323` | Accent |
| Chili | `#E4502F` | Accent. No white text on it at small sizes; use `#C93F1E` for that |
| Pacific | `#20B2AA` | Accent |
| Agave | `#B5D334` | Accent |
| Pink Moment | `#F6A6B8` | Accent |
| Lilac | `#8E6CE0` | Accent |

City themes: Ventura → Pacific, Ojai → Pink Moment, Oxnard → Chili `#C93F1E`,
Thousand Oaks → Agave, Camarillo → Marigold. Every text/background pair must pass WCAG AA on every theme.

Voice: friends-first with a wink, "Sunny Scrappy" look, mutt mascot. Domain: joinderps.app.
