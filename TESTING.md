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
