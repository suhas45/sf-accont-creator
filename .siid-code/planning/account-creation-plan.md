# Original Request

Create an Account creation feature using a Lightning Web Component (accountCreator) and a server-side Apex service (AccountService) with accompanying tests and metadata; deploy Apex first, then the LWC, using the provided <sf_deploy_metadata> tool. Provide final attempt_completion report including deploy/test results and a permissions checklist.

---

# Phase Breakdown

Phase 1 — Implement Apex service & tests (deliver before LWC)
- Goal: Implement server-side logic following the Service pattern and add test coverage.
- Deliverables:
  - force-app/main/default/classes/AccountService.cls
  - force-app/main/default/classes/AccountService.cls-meta.xml
  - force-app/main/default/classes/AccountServiceTest.cls
  - force-app/main/default/classes/AccountServiceTest.cls-meta.xml
- Notes:
  - Class must be `public with sharing` and expose `@AuraEnabled public static Map<String,Object> createAccount(Map<String,Object> accountData)`.
  - Validate Name server-side; enforce FLS/CRUD via Schema or Security.stripInaccessible.
  - Return Map with keys: `success` (Boolean), `accountId` (Id or null), `errors` (List<String>).
  - Tests must include positive (valid insert) and negative (missing Name) cases and produce meaningful coverage.
  - Ensure metadata XML files exist and are correct.

Phase 2 — Deploy Apex (must succeed before LWC deploy)
- Goal: Deploy only the Apex class metadata paths using <sf_deploy_metadata>.
- Steps:
  1. Run: <sf_deploy_metadata> with the Apex class metadata paths (only the two class metadata paths or package containing them as required by tool).
  2. Ensure test execution during deployment (e.g., RunLocalTests / default that runs local tests) so AccountServiceTest runs.
- Expected outputs:
  - Deployment success or failure messages.
  - Test run results and code coverage summary.
- If failure: capture errors and iterate fixes in Phase 1.

Phase 3 — Create LWC bundle
- Goal: Implement LWC UI that calls AccountService.createAccount imperatively.
- Deliverables:
  - force-app/main/default/lwc/accountCreator/accountCreator.js
  - force-app/main/default/lwc/accountCreator/accountCreator.html
  - force-app/main/default/lwc/accountCreator/accountCreator.js-meta.xml
  - (optional) force-app/main/default/lwc/accountCreator/accountCreator.css
- Behavior requirements (client-side):
  - Form fields: Account Name (required), Phone, Website, Industry, Type (picklist), AnnualRevenue, Billing Street/City/State/PostalCode/Country.
  - Client validation: Name required; AnnualRevenue numeric if provided.
  - On submit, call Apex method `AccountService.createAccount` imperatively and show success or error toast/messages.
  - Use lightning-input, lightning-combobox, lightning-button and SLDS.
- Note: LWC imports Apex method; must only be deployed after Apex is available in org.

Phase 4 — Deploy LWC
- Goal: Deploy only the LWC component path using <sf_deploy_metadata> after Apex deployment success.
- Steps:
  1. Run: <sf_deploy_metadata> with the LWC component path (force-app/main/default/lwc/accountCreator)
  2. Validate deployment success and manual QA in a sandbox or scratch org if available.
- Expected outputs:
  - Deployment success messages and any warnings.

Phase 5 — Validation, tests & finalization
- Goal: Run final validations, capture test coverage, and prepare attempt_completion report.
- Deliverables / outputs to produce for attempt_completion:
  - Phase Status: SUCCESS | PARTIAL | FAILED
  - Work Completed: brief list
  - Deliverables Created: list exact filenames
  - Deployment status for Apex and LWC (dry-run results and actual deploy)
  - Test results and code coverage summary
  - Any errors/warnings and next steps (permission changes required)
- Permissions checklist to include (not applied in code):
  - Grant Create/Edit on Account to Sales Executive profile or appropriate permission set.
  - Field-level security: Make required fields (Name, fields used by component) visible/editable for Sales Executives.
- If any deployment fails, capture error output and propose fixes (syntax, FLS, missing metadata, test failures).

---

# Execution Plan & Order of Operations (detailed)
1. Implement Apex files (Phase 1 deliverables). Run local unit tests locally if possible.
2. Deploy Apex via <sf_deploy_metadata> (Phase 2). Ensure tests run (RunLocalTests or appropriate flag).
   - If tests fail, fix Apex or tests and redeploy until successful.
3. Implement LWC files (Phase 3 deliverables).
4. Deploy LWC via <sf_deploy_metadata> (Phase 4).
   - Verify component is available and imports execute fine.
5. Run final validation (Phase 5): exercise component manually or automated UI tests; collect logs and coverage.
6. Prepare attempt_completion report with all required sections and permissions checklist.

---

# Execution Log Template

Use this template to record each step during execution. Keep entries chronological.

| Timestamp (UTC) | Phase | Action | Target Files/Commands | Status | Output / Notes |
|---|---|---|---:|---:|---|
| YYYY-MM-DDThh:mm:ssZ | Phase 1 | Create Apex service & tests | force-app/main/default/classes/AccountService.cls, AccountServiceTest.cls | TODO -> SUCCESS/FAILED | (compile errors, test failures, etc.) |
| YYYY-MM-DDThh:mm:ssZ | Phase 2 | Deploy Apex | <sf_deploy_metadata> --paths "force-app/main/default/classes" --metadata apexclass | TODO -> SUCCESS/FAILED | (deployment logs, test summary, errors) |
| YYYY-MM-DDThh:mm:ssZ | Phase 3 | Create LWC bundle | force-app/main/default/lwc/accountCreator/* | TODO -> SUCCESS/FAILED | (lint issues, compile issues) |
| YYYY-MM-DDThh:mm:ssZ | Phase 4 | Deploy LWC | <sf_deploy_metadata> --paths "force-app/main/default/lwc/accountCreator" | TODO -> SUCCESS/FAILED | (deployment logs) |
| YYYY-MM-DDThh:mm:ssZ | Phase 5 | Run validations & finalize | n/a | TODO -> SUCCESS/FAILED | (test results, coverage, manual QA notes) |


# Failure Mode & Recovery Guidance
- Apex compile/test failures: inspect stack trace, fix code or tests, ensure correct FLS checks and Schema usage, re-run deployment.
- Deployment rejects due to missing metadata references: ensure correct metadata XMLs and only deploy specified paths.
- LWC import errors after deploy: verify Apex class is deployed and method signature matches referenced import; if names differ, fix either reference or class and redeploy.
- Test coverage shortfall: add/adjust tests in AccountServiceTest to exercise branches (positive/negative flows).

---

# Quick Checklist Before Starting
- [ ] Local dev environment has <sf_deploy_metadata> available and configured.
- [ ] Confirm target org and test run level (RunLocalTests or org default) for Apex deployment.
- [ ] Filesystem ready with exact target paths.
- [ ] Prepare attempt_completion template to collect outputs.


# Notes
- The plan assumes the orchestrator will run the <sf_deploy_metadata> steps; include exact deployment outputs in the final attempt_completion result.
- Do not modify profiles in code; include permissions checklist as instructed.


# End of Plan
