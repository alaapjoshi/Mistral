# Regenerate portfolio graphics

The HTML files retain the original editable layouts. Final PNGs use the accompanying AppKit renderer because web snapshots could not run reliably in the checking environment. No Chrome is required. The diagrams describe verified source architecture; they do not depict app screens or measured results.

From the repository root on macOS:

```bash
swiftc docs/images/src/render.swift -o /tmp/mistral-render
/tmp/mistral-render "$PWD/docs/images"
```

This creates four PNGs at twice the design dimensions. The system font is the standard's permitted fallback.
