# PDF Service — API Contract

> FastAPI microservice for filling USCIS and court forms. Deployed on Railway, proxied via Next.js API routes at `/api/forms/`.

## Base URL

```
Production: https://{railway-domain}
Development: http://localhost:8000
```

## Authentication

All requests must include:

```
Authorization: Bearer {PDF_SERVICE_SECRET}
```

The Next.js API route (`/api/forms/fill`) acts as a proxy — the browser never calls the PDF service directly.

---

## Endpoints

### `POST /forms/fill`

Fill a USCIS form with client data.

**Request:**

```json
{
  "form_type": "I-130",
  "client_data": {
    "first_name": "string",
    "last_name": "string",
    "date_of_birth": "YYYY-MM-DD",
    "a_number": "string",
    "country_of_birth": "string",
    "nationality": "string",
    "address": {
      "street": "string",
      "city": "string",
      "state": "string",
      "zip": "string",
      "country": "string"
    }
  },
  "overrides": {
    "field_name": "custom_value"
  }
}
```

**Response (success):**

```json
{
  "pdf_url": "https://storage.supabase.co/.../filled_I-130.pdf",
  "filled_fields": ["Pt1Line1a_FamilyName", "Pt1Line1b_GivenName", "..."],
  "missing_fields": ["Pt3Line2_SSN"],
  "form_type": "I-130",
  "pages": 12
}
```

**Response (error):**

```json
{
  "error": "Unsupported form type: X-999",
  "supported_forms": ["I-130", "I-485", "I-765", "I-131", "I-589", "G-28"]
}
```

**Status codes:**

| Code | Meaning |
|------|---------|
| 200 | Form filled successfully |
| 400 | Invalid request (missing fields, bad form type) |
| 401 | Invalid or missing `PDF_SERVICE_SECRET` |
| 500 | PDF processing error |

---

## Supported Forms

| Form | Description | Field Count (approx.) |
|------|-------------|----------------------|
| I-130 | Petition for Alien Relative | ~60 |
| I-485 | Adjustment of Status | ~80 |
| I-765 | Employment Authorization | ~40 |
| I-131 | Travel Document | ~35 |
| I-589 | Asylum Application | ~120 |
| G-28 | Notice of Entry of Appearance | ~15 |

---

## Field Mapping

Each form has a mapping file that translates client data fields to PDF form field names:

```
client.last_name  →  form1[0].Page1[0].Pt1Line1a_FamilyName[0]
client.first_name →  form1[0].Page1[0].Pt1Line1b_GivenName[0]
client.dob        →  form1[0].Page1[0].Pt2Line1_DateOfBirth[0]
```

The `overrides` parameter allows manually setting any field, bypassing the automatic mapping.

---

## Implementation Notes

- PDF filling uses PyPDF2/pdfrw for form field manipulation
- Blank form templates are stored in the service (not downloaded at runtime)
- Filled PDFs are uploaded to Supabase Storage under `{firm_id}/{matter_id}/`
- The service is stateless — no database connection, all data passed in the request
