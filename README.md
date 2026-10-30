# API QA Portfolio

Postman API tests for JSONPlaceholder and DummyJSON, with repeatable Newman execution and a prepared GitHub Actions workflow.

## Verified result

The local automated regression run on October 30, 2026 passed **16 requests and 74 assertions, with zero failures**. This covers the six JSONPlaceholder regression requests and EC-001 through EC-010. See `evidence/local-validation.md` and the saved JSON/JUnit reports in `evidence/`.

The portfolio owner also reported all e-commerce requests passing in Postman. This is separate from the independently recorded Newman execution. The GitHub workflow is prepared but has not yet run on GitHub.

## Run on your computer

Install Node.js 24, open a terminal in this project folder, then run:

```sh
npm ci --ignore-scripts --no-audit --no-fund
npm test
```

No API keys or Postman account credentials are required. JSON and JUnit reports are saved under `reports/`. Any failed request or assertion causes the command to fail; failures are not suppressed and tests are not automatically retried.

## What is included

| File | Purpose |
| --- | --- |
| `collections/portfolio.postman_collection.json` | Unchanged 36-request export supplied by the portfolio owner |
| `collections/regression.postman_collection.json` | Focused automated gate: six regression requests plus ten e-commerce requests |
| `.github/workflows/api-regression.yml` | Runs the gate on pushes, pull requests, or a manual start |
| `package-lock.json` | Locks the installed runner and dependencies |
| `evidence/` | Recorded local run and preparation notes |

The full collection includes learning exercises and overlapping functional, negative, and contract coverage. They are preserved outside the focused CI gate. `npm run test:full` runs that original export as-is and can expose unfinished exercises; it is not claimed as a verified passing suite.

## Test coverage

- JSONPlaceholder: existing resource, filtered collection, create, full update, partial update, and delete.
- DummyJSON: product list, single product, nonexistent product (expected 404), pagination, search with matches, search without matches, JSON schema validation, simulated create (expected 201), update, and delete.
- Checks cover response status, required fields, field types, values, collection size, pagination metadata, search relevance, and deletion indicators.

The automation copy removes unused GET/DELETE bodies and explicitly sets JSON Content-Type on three JSONPlaceholder requests. Test assertions are unchanged. Details are in `evidence/preparation-notes.md`.

## Run on GitHub

1. Create or choose a GitHub repository for this portfolio.
2. Add the **contents of this folder** to the repository root, including the hidden `.github` folder and `package-lock.json`. Do not upload `node_modules`.
3. Push the files. Open the repository's **Actions** tab and select **API regression**.
4. Review the run. If it passes, record the run URL as CI evidence. If it fails, download `api-regression-reports` and inspect the failed assertion or network error.
5. To rerun manually, choose **Run workflow** on that workflow's page.

The workflow installs locked dependencies, runs the same `npm test` command verified locally, and saves reports even if tests fail. Reports are retained for 14 days. The workflow has read-only repository contents permission. There is no scheduled run configured.

## Limits and interpretation

These are public practice services. Changes in their test data or availability can cause failures independently of your collection. Diagnose such failures before changing expectations.

DummyJSON create/update/delete operations are simulations and do not persist changes. This suite does not claim persistent CRUD validation. It also does not cover authentication, performance/load testing, security testing, carts, or checkout. Search matching across title/description reflects the observed practice API behavior rather than a formal specification of its search algorithm.

## References

- [Postman Newman documentation](https://learning.postman.com/docs/reference/newman-cli/command-line-integration-with-newman/)
- [DummyJSON Products API](https://dummyjson.com/docs/products)
- [JSONPlaceholder guide](https://jsonplaceholder.typicode.com/guide/)
- [GitHub setup-node action](https://github.com/actions/setup-node)
- [GitHub report artifact action](https://github.com/actions/upload-artifact)
