# Saved Independent Review Template

Translate headings and prose into the review's language. Keep paths, identifiers, commands, severity labels, and URLs unchanged. A reader without access to the conversation must be able to follow the saved review.

```markdown
# [Subject] — INDEPENDENT REVIEW

## Review Metadata

- **Reviewing agent**: claude
- **Created**: YYYY-MM-DD HH:MM KST
- **Subject**: [what was reviewed]
- **Review request**: [what the user asked to determine]
- **Inputs**: [paths, URLs, commit or diff range, pasted response, or other identifiers]

## Background and Scope

[Include what was not reviewed.]

## Evidence Reviewed

## Analysis

## Conclusion

## Limitations and Open Questions

[Include skipped verification; write "none identified" when there are none.]
```

When severity is useful, write each finding in Analysis as:

```markdown
### [critical|major|minor|question|nit] Short title

- **Location**: `path/to/file:line`
- **Evidence**:
- **Impact**:
- **Recommendation**: [not applied]
```
