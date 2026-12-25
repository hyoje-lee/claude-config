# Report Format

1. **Findings**, first and ordered by severity, one bullet each. Explain the
   impact, not just the symptom, and suggest the smallest fix. If no exact line
   fits, cite the function or nearest hunk. If a finding is uncertain, say what
   assumption it depends on.

   ```markdown
   - High — `path/to/file.ext:123`: The change does X, which can cause Y when Z happens. Suggestion: do A instead.
   ```

2. **Open questions / assumptions**, only when a conclusion depends on missing context.
3. **Change summary**, optional and short.
4. **Verdict**: `Approve`, `Comment`, or `Request changes`, plus one sentence explaining why.

If there are no material issues, write `No material findings.` followed by any
residual risk, such as thin test coverage. Do not pad with praise or style notes.
