# Surfaced catalog: a single "Test Suite" entry

manifest.json intentionally surfaces ONE aggregate row (id ts-full, kind tool-pack,
installer install-all.sh) under group "Test Suite" - so the Tools tab shows a single
generic entry and does not list the individual tools. That entry's installer
(installers/install-all.sh) runs all nine category installers in order, honoring each
script's arch/capability guards so components this machine can't run are skipped (the
run still succeeds). Because the app's tool-pack installer only fetches common.sh +
the named installer, install-all.sh fetches the nine category scripts itself from the
repo raw base at install time. Full per-tool detail (for maintenance) is kept in
tools-index.json, which is NOT the surfaced manifest.

---

# How this maps to AIME's existing "Local AI > Tools" tab

Studied from the 2.8.x source (branch aime-2.8-private), files under
packages/aime/desktop/local_ai/.

## What the current Tools tab actually is

The tab ("Check 3rd Party Sources" toggle, search, "Show installed",
"Install ticked tools...") is driven by three independent catalog sources:

1. **Recommended** - a *built-in* Python list in  local_ai/catalog.py  ( _tools() ).
   Entries are hard-coded in the app; they are NOT fetched from any external repo.
2. **MCP Registry** - fixed URL  registry.modelcontextprotocol.io/v0/servers?limit=40
   (sources.py MCP_URL). Entries become MCP servers.
3. **Flathub** - fixed URL  flathub.org/api/v2/search  for AI/LLM/speech/image apps.

The "3rd party sources" switch is a single boolean ( local-ai-sources.json : {"enabled":true} ).
**There is no field anywhere to add a custom/external source URL** (no way to register
"the venuspcs GitHub" as a source). The only external catalogs are the two fixed URLs above.

## The real entry schema (the "Recommended" / catalog.py shape)

This is the only entry shape that supports a license gate, hardware-fit filtering and a
pinned GitHub download. Fields seen in catalog.py:

    {
      "id":          "ollama-qwen3-8b",         # unique id
      "name":        "Qwen3 8B (Ollama)",       # display name
      "kind":        "ollama-model",            # SELECTS a hard-coded install handler
      "group":       "Language models",         # category label shown in the UI
      "summary":     "....",                    # one-line description
      "license":     "Apache-2.0 (Qwen)",
      "license_text":"....",                    # shown in the license-accept dialog
      "size_bytes":  5200000000,
      "size_label":  "~5.2 GB",
      "fit": { "min_vram_mb":0, "min_ram_mb":8000, "min_disk_bytes":6000000000,
               "tight_vram_mb":6000, "tight_ram_mb":12000 },
      # kind-specific extras, e.g. for a download:
      "url": "https://github.com/.../asset", "sha256": "....", "bytes": 123
    }

The MCP shape (sources.py _tool / parse_mcp) is different and only yields
npx / uvx / docker / remote MCP servers.

## What "Install ticked tools..." actually runs (install.py install_one)

"kind" dispatches to a FIXED set of handlers only:

    ollama-model  -> ollama pull <model>
    piper-voice   -> fetch a Piper voice
    cline         -> install the Cline VS Code extension
    yue2 / yue2-weights / freevideo / voicebox / hermes -> their bespoke installers
    (an _install_appimage helper exists for AppImage assets)
    mcp           -> add an MCP server (npx -y / uvx / docker run / remote) to config.json
    flatpak       -> flatpak install --user -y flathub <app_id>

Downloads go through _download() with SHA-256 pinning and a HOST ALLOWLIST limited to
github.com, objects.githubusercontent.com, release-assets.githubusercontent.com.

There is **no** "arch" field (no amd64/aarch64 filtering) and **no** generic
"run this installer script" / "apt install this CLI package" / "download this CLI
tarball into the Tools dir and expose it on PATH" kind.

## Verdict: can the current tab install these CLI tools?

**No.** As of 2.8.x the Tools tab can only:
  - add MCP servers (npx/uvx/docker/remote), or
  - install Flathub desktop apps, or
  - run the handful of hard-coded "Recommended" installers.

It cannot install nmap / metasploit / hashcat / etc., and it cannot load an external
manifest from the venuspcs GitHub. So this repo cannot plug into 2.8.x unchanged.

## App-side change required in 2.9.0 (Phase 2 - do NOT build now)

To make this source work, 2.9.0 needs:

1. **External source loader** - let the Tools tab fetch a manifest.json from a pinned
   GitHub raw URL (reuse _download's allowlist + SHA pinning), merging its entries like
   the "Recommended" catalog. One extra source constant is enough; no free-text URL box
   is required to stay "hidden".
2. **A new install kind**, e.g.  "tool-pack"  / "script" , that:
   - downloads the pinned per-tool installer script (or the whole repo tarball) via the
     allowlisted _download(), verifies SHA-256,
   - runs it with argv (no shell string) into  tools_dir()/testsuite/<id>/ ,
   - records what landed so Security Lab tool-calling can find it.
3. **An "arch" field** ("amd64" | "arm64" | "any") + a capability check surfaced by
   hardware.py, so heavy x86_64 packs show "requires x86_64 / install on the Rig" on
   the Pi5 instead of failing.
4. The  "group"  field already exists -> set it to  "Test Suite"  for every entry.
5. Sandbox: raw-socket / monitor-mode tools (nmap SYN, masscan, aircrack, responder)
   need host networking / caps the Flatpak lacks; those run via flatpak-spawn --host
   or are documented as host-helper only (still an open decision in the roadmap).

Until (1)-(3) exist in the app, this repo is a staged source: complete and honest,
but not yet loadable by the shipping app.
