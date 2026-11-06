# CV repo

Jekyll site (published from `gh-pages`, **public repo**) + a script that prints it to PDF.

## Where things live

- `_data/experience.yml` — the bank: per role a `summary`, a pool of tagged `highlights`
  (`extra: true` = hidden on the public CV), and `tools`.
- `_private/notes.yml` — gitignored raw notes per role id (context, numbers, stories).
  Template: `_private/notes.example.yml`.
- `_variants/<name>.yml` — gitignored tailored versions, layered over `_config.yml`.
  Documented by `_variants/example.yml` (committed).
- `_layouts/resume.html` — renders roles, applying `site.tailor[job.id]` when present.

## Tailoring for a job description

1. Read the job description, `_data/experience.yml`, and `_private/notes.yml` if it exists.
2. Write `_variants/<company-role>.yml`:
   - pick + order bullets per role by id; reword with `{text: ...}` only using facts from
     the bank or notes — never invent achievements, numbers or tools
   - override `summary`, `resume_header_intro`, `resume_title` as needed
   - set `show_role_tools: true` only if the spec emphasises specific tools/stack;
     then set per-role `tools` overrides to surface the relevant ones first
   - `hide: true` for roles that don't help; optional `skills:` to replace the Tools section
3. Build: `./_scripts/build-pdf.sh <company-role>` → `_variants/pdf/<company-role>.pdf`.
   Keep it to the same page count as the public CV unless asked otherwise.
4. New good material (bullets, tools) goes back into the bank so future versions can use it.
   Mark bullets `extra: true` if they shouldn't appear on the public CV.

Never commit `_private/` or tailored `_variants/` files.

## Public CV

`./_scripts/build-pdf.sh` → `sam-watts-cv.pdf`. CI rebuilds it on push to `gh-pages`.
