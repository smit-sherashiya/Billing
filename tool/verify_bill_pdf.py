"""Verify Phase 4 Bill PDF fixtures with pypdf and pdfplumber."""

from __future__ import annotations

import json
import re
from pathlib import Path

import pdfplumber
from pypdf import PdfReader


ROOT = Path(__file__).resolve().parents[1]
PDF_DIR = ROOT / "output" / "pdf" / "bills"
FIXTURES = [
    "bill_reference_same_state.pdf",
    "bill_long_content.pdf",
    "bill_finalised_edited_r003.pdf",
    "bill_linked_challan_updated_r004.pdf",
]
BOUNDARY_FIXTURES = [
    "bill_zero_due_days.pdf",
    "bill_month_end_due.pdf",
    "bill_year_end_due.pdf",
    "bill_leap_year_due.pdf",
    "bill_positive_roundoff.pdf",
    "bill_negative_roundoff.pdf",
    "bill_missing_optional_fields.pdf",
]


def compact(value: str | None) -> str:
    return re.sub(r"\s+", "", value or "")


def verify(path: Path) -> dict[str, object]:
    reader = PdfReader(path)
    if len(reader.pages) != 1:
        raise AssertionError(f"{path.name}: expected one page")
    media = reader.pages[0].mediabox
    width = float(media.width)
    height = float(media.height)
    if abs(width - 595.27559) > 0.02 or abs(height - 841.88976) > 0.02:
        raise AssertionError(f"{path.name}: expected A4, got {width} x {height}")

    with pdfplumber.open(path) as document:
        page = document.pages[0]
        text = page.extract_text() or ""
        normalized = compact(text)
        required = [
            "TAXINVOICE",
            "JAYTEX",
            "BILLNO.42",
            "ChallanNo:42",
            "DueDays:30",
            "DueDate:31/08/2026",
            "2970.5",
            "26.50",
            "78,718.25",
            "82,654.00",
            "EightyTwoThousandSixHundredFiftyFourOnly",
            "AuthorisedSignatory",
            "OriginalforBuyer",
            "DuplicateforSupplier/Trans.",
            "TriplicateforSupplier",
            "accounts@jaytex.example",
            "BankDetails",
            "TermsandConditions",
        ]
        for label in required:
            if compact(label) not in normalized:
                raise AssertionError(f"{path.name}: missing {label!r}")
        if "SpeedyBill" in normalized:
            raise AssertionError(f"{path.name}: contains application branding")
        if "IGST" in normalized:
            raise AssertionError(f"{path.name}: contains unsupported IGST")
        if "CGST" not in normalized or "SGST" not in normalized:
            raise AssertionError(f"{path.name}: missing same-state tax components")
        if "Subtotal" in normalized:
            raise AssertionError(f"{path.name}: contains a Bill subtotal row")
        if "Pre-RoundTotal" in normalized or "Round-Off" in normalized:
            raise AssertionError(f"{path.name}: exposes hidden rounding detail")

        words = page.extract_words()
        if not words:
            raise AssertionError(f"{path.name}: no extractable words")
        for word in words:
            if (
                word["x0"] < -0.1
                or word["x1"] > page.width + 0.1
                or word["top"] < -0.1
                or word["bottom"] > page.height + 0.1
            ):
                raise AssertionError(
                    f"{path.name}: text outside page bounds: {word['text']!r}"
                )
        return {
            "file": path.name,
            "pages": 1,
            "width": width,
            "height": height,
            "words": len(words),
            "text_within_page_bounds": True,
            "tax_layout": "CGST_SGST",
        }


def verify_boundary(path: Path) -> dict[str, object]:
    reader = PdfReader(path)
    if len(reader.pages) != 1:
        raise AssertionError(f"{path.name}: expected one page")
    media = reader.pages[0].mediabox
    width = float(media.width)
    height = float(media.height)
    if abs(width - 595.27559) > 0.02 or abs(height - 841.88976) > 0.02:
        raise AssertionError(f"{path.name}: expected A4")
    with pdfplumber.open(path) as document:
        page = document.pages[0]
        normalized = compact(page.extract_text())
        for label in ["TAXINVOICE", "BILLNO.42", "ChallanNo:42"]:
            if compact(label) not in normalized:
                raise AssertionError(f"{path.name}: missing {label!r}")
        if "SpeedyBill" in normalized:
            raise AssertionError(f"{path.name}: contains application branding")
        if "Subtotal" in normalized:
            raise AssertionError(f"{path.name}: contains a Bill subtotal row")
        if "Pre-RoundTotal" in normalized or "Round-Off" in normalized:
            raise AssertionError(f"{path.name}: exposes hidden rounding detail")
        words = page.extract_words()
        for word in words:
            if (
                word["x0"] < -0.1
                or word["x1"] > page.width + 0.1
                or word["top"] < -0.1
                or word["bottom"] > page.height + 0.1
            ):
                raise AssertionError(
                    f"{path.name}: text outside page bounds: {word['text']!r}"
                )
        return {
            "file": path.name,
            "pages": 1,
            "width": width,
            "height": height,
            "words": len(words),
            "text_within_page_bounds": True,
        }


def main() -> None:
    reports = [verify(PDF_DIR / name) for name in FIXTURES]
    reports.extend(verify_boundary(PDF_DIR / name) for name in BOUNDARY_FIXTURES)
    disabled = PDF_DIR / "bill_copy_labels_disabled.pdf"
    with pdfplumber.open(disabled) as document:
        disabled_text = compact(document.pages[0].extract_text())
        for label in ["OriginalforBuyer", "DuplicateforSupplier/Trans.", "TriplicateforSupplier"]:
            if label in disabled_text:
                raise AssertionError(f"{disabled.name}: copy label was not disabled")
    report = PDF_DIR / "verification_report.json"
    report.write_text(json.dumps(reports, indent=2), encoding="utf-8")
    print(f"Verified {len(reports)} Bill fixtures. Report: {report}")


if __name__ == "__main__":
    main()
