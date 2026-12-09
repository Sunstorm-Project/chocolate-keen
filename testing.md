# Solaris SPARC test results

## Supervised TCX gameplay

The November 3, 2026 gameplay trace shows the test harness injecting press
and release events and the renderer reaching level 1. At the end of the
recorded level 1 sequence, the game reported 24.2, 24.0, and 24.5 fps over
three successive samples.

The trace also recorded a transition from the 1152×900 desktop to an
800×600 TCX display mode and a return to 1152×900. The supervisor reported
that final restoration completed.

This covers a supervised display-mode transition, injected gameplay input,
and restoration for one run. The trace does not measure sustained audio
performance or cover other levels.

## Engine-only package qualification

- GCC 15.3 built the engine for Solaris 7 SPARC.
- The staging archive contained no episode data. The SPARC binary contained all three generated GNU Unifont tables.
- Solaris 7 QEMU installed the engine package into an alternate root. Native dynamic linking resolved all libraries.
- The alternate-root sparchw postinstall could not load its kernel module. The engine smoke test used the installed sparchw user-space files and bypassed the alternate-root dependency status check.
- The engine started with SDL's dummy video backend. With locally supplied Keen 1 files, the engine opened a Chocolate Keen window on Xsun.
- A direct XGetImage probe captured the Keen 1 window after eight seconds. The sampled frame was uniform dark blue, so the test establishes window creation only. Visible gameplay remains unverified.

- A standalone SDL2 drawing control reproduced the blank frame on Xsun. SDL reported an INDEX8 window surface with 256 palette entries, yet mapped black and white to pixel index 0. Surface update returned success. A native xterm control displayed text in the same environment.
- On Solaris 7 Xsun, a standalone control exercised the same SDL_GetWindowWMInfo, XGetWindowAttributes, XQueryColors, SDL_SetPaletteColors, and SDL_UpdateWindowSurface calls as the candidate patch. Black and white mapped to indices 0 and 255 and both appeared in the captured window. The control queried the SDL window colormap directly and did not replace it.
- The palette-fixed SVR4 package built with GCC 15.3 and installed over the earlier candidate on Solaris 7 SPARC QEMU. Xsun displayed the launcher with a selectable Keen 1 v1.31 entry and displayed the episode introduction when started directly. First and second captures respectively contained 6 and 6 colors in the launcher and 8 and 9 in the episode. The earlier candidate produced single-color frames. This run did not verify gameplay input or physical TCX.
