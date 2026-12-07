# Repository privacy and publication

Current personal host composition has been moved to a separate private flake;
this public flake exports reusable modules. It is not an anonymized-history
template: the split does not remove prior commits or Git identity metadata.
See [module layout](module-layout.md) for the public/private boundary. The principles
below apply across the repository.

## Safe public content

Reusable modules, dependency pins, generic architecture, synthetic fixtures,
security invariants and reviewed procedures are suitable for publication when
they contain no credentials, operational evidence or identifying deployment data.
Document the behavior of the code, not a real-time inventory of personal services.
Use obvious placeholders in documentation only, never in a required active setting.

Keep actual host identities, addresses, access mappings, private repository paths,
resource inventories, provider accounts, monitoring gaps, validation reports,
logs, incident artifacts and recovery notes outside this checkout with appropriate
access controls and encrypted backup. Never use Markdown as a secret vault.

## Configuration requires a deliberate privacy choice

Operating-system source commonly contains usernames/home paths, Git identity,
hostnames, filesystem/LUKS identifiers, access principals and service topology.
Some are required for boot or authentication; none should be changed merely to
silence a scanner. Disk UUIDs/public keys are not passwords, but can be identifying.
Dependency hashes are integrity data, not secret keys.

A **private host-composition flake** now contains identity/access/hardware settings
and deployment-specific modules, consuming public reusable modules. Its local
development source must be pinned/reviewed before distribution. Preserve fail-closed
external dependencies and test every host before activation. Do not silently
substitute values, edit generated hardware, omit required modules or add permissive
access defaults. No system switch or remote publication is implied by this split.

Making a repository private limits future access; it does not erase existing
public copies. A clean public template repository can avoid publishing old
personal history, but does not retract the original repository's disclosures.

## Local review method and limitations

A local review can inventory tracked/untracked/ignored paths, inspect all locally
available Git blobs, examine commits reachable through refs/reflogs, count author
identity metadata, flag common credential formats and identify image metadata
containers. Record file/line/object references privately; never matching values.
Do not read known credential files unnecessarily or test suspected keys online.

Heuristic pattern checks are not a guarantee of credential absence. They can miss
unusual formats, high-entropy secrets without known prefixes, compressed/binary
payloads and hidden image metadata. Placeholder examples can be false positives.
A flagged path or word such as “password” is not evidence of a leaked credential.
Local review does not inspect un-fetched remote objects, hosted caches, pull
requests, forks, clones, global credential stores, chat transcripts or tool logs.
Use a maintained secret scanner with redacted output as an additional separately
approved check before publication when appropriate.

## Review before staging or publishing

1. Inspect new files as well as `git diff`; avoid broad `git add .` when operational
   material is present. Ignore rules are guardrails, not confidentiality controls,
   and do not affect already-tracked files or `path:.` source snapshots.
2. Check for credentials, personal identities/paths, private URLs, screenshots,
   real network fixtures and raw support bundles. Keep useful originals privately
   before sanitizing public documentation.
3. Ensure sanitized docs remain correct: clearly mark placeholder host names,
   host-specific prerequisites and required approval before activation.
4. Keep risk reports and unresolved deployment findings private. Publish only
   deliberately reviewed summaries, not inventories or a “secret-free” guarantee.
5. Do not push, upload scan results or rewrite history automatically as part of
   review. Obtain explicit authorization for remote or destructive operations.

## Existing history and incidents

Current-file edits do **not** remove content from commits, reflogs, dangling local
objects, hosted views, forks, clones or caches. Git author/committer identity is
part of commit metadata; `.mailmap` changes presentation, not the stored identity.

If a real credential is found, revoke/rotate it first through a trusted channel,
assess use and exposure, then plan cleanup. Rewriting history, force-pushing,
garbage collection and coordinating other clones are consequential separate
operations requiring explicit approval. A rewrite cannot guarantee deletion from
third-party copies. Do not rewrite personal history merely to produce a green scan.
