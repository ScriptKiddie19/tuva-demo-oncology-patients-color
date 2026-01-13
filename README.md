### Methodology
- Cancer Definition
* Cancer patients were defined using ICD-10 diagnosis codes associated with malignant neoplasms. These codes are available online https://www.icd10data.com/ICD10CM/Codes/C00-D49
Codes were migrated into a centrally maintained seed file (cancer_icd10_codes.csv) and joined to claims data to ensure a consistent and auditable definition of oncology across the project.
* A patient was classified as part of the oncology cohort if they had at least one medical claim containing a qualifying cancer ICD-10 diagnosis code.

### Data Handling & Ambiguities
- Medical vs. Pharmacy Claims: Medical and pharmacy claims were staged separately and later unified to preserve source-level granularity.
* Diagnosis Ambiguity: Claims that match to any cancer ICD-10 code was enough basis to flag the claim as oncology-related.
* Cohort Stability: Cohort logic was centralized in intermediate models to ensure downstream marts used a single source of truth.
* Patients were classified as "active" if they had at least one claim (medical or pharmacy) with a service end date within the **last 12 months** from the analysis date.

**Care Setting Standardization**: Care settings were standardized into seven categories:
- Inpatient
- Outpatient
- Emergency Room
- Pharmacy
- Home Health
- Skilled Nursing
- Other

### Key Findings (Executive Summary)
- Prevalence: A distinct oncology cohort was successfully identified using diagnosis-driven logic, to derive oncology patients across medical and pharmacy claims
Cost Drivers:
* The largest incurred cost are by oncology patients who suffer from Neck and Head cancer. Even though the total patients diagnosed were the least, the overall total cost incurred on a per patient average is significantly larger which suggests higher treatment intensity or complexity. In contrast, categories like Male Genital cancers, while having the highest total spend, have a lower cost per patient due to large patient volume.
### Top Cancer Types (Patient Count)
| Cancer Type      | Patients | % of Cohort | Total Spend ($) | Avg Spend per Patient ($) |
| ---------------- | -------- | ----------- | --------------- | ------------------------- |
| **Male Genital** | 111      | **43.9%**   | 1,165,776.03    | **10,502.49**             |
| **Blood Cancer** | 35       | 13.8%       | 523,620.84      | **14,960.60**             |
| **Digestive**    | 22       | 8.7%        | 228,857.10      | 10,402.59                 |
| **Urinary**      | 22       | 8.7%        | 268,713.19      | **12,214.24**             |
| **Endocrine**    | 20       | 7.9%        | 177,874.90      | 8,893.74                  |

* Emergency Room utilization is costly on a per-patient basis, likely reflecting acute episodes or late-stage complications rather than routine care.
* Pharmacy costs remain a major driver, consistent which correlates with the high cost of oncology specialty medications.

### Cost Per Patient by Service
| Service Type       | Patients | Total Cost ($) | Cost per Patient ($) |
| ------------------ | -------- | -------------- | -------------------- |
| **Other**          | 504      | 2,673,407.76   | **5,304.78**         |
| **Emergency Room** | 496      | 1,547,714.96   | **3,120.41**         |
| **Pharmacy**       | 376      | 896,333.38     | **2,383.86**         |
| Inpatient          | 190      | 351,179.92     | 1,848.32             |
| Outpatient         | 476      | 296,490.04     | 622.88               |
| Home Health        | 28       | 5,471.46       | 195.41               |

###

### AI Usage:
* Assisted in drafting initial SQL patterns and conditionals, also providing a way to provide a high level bucketing on the ICD-10 codes and patients undergoing active treatment of cancer
* Proofread work if there were any gaps within my logic, primarily when utilizing calculated fields or refining bucketing logic if needed
* Generate ERD's on patients claims relationship, different claim types
