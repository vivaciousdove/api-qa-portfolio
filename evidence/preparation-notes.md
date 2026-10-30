# Preparation notes

The original 36-request export is preserved unchanged. The automation copy selects the Regression and E-commerce API folders (16 requests). Functional, Negative, Contract and empty Smoke folders remain in the full source, but are outside this focused gate.

Transport cleanup in automation copy only:
- RG-002 GET Posts Collection Regression: removed unused request body in automation copy
- RG-003 POST Create Post Regression: made JSON Content-Type explicit in automation copy
- RG-004 PUT Full Update Regression: made JSON Content-Type explicit in automation copy
- RG-005 PATCH Partial Update Regression: made JSON Content-Type explicit in automation copy
- RG-006 DELETE Post Regression: removed unused request body in automation copy

Assertions were not weakened or altered. Run results are generated separately. No GitHub run has been performed.
