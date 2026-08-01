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
    "bill_interstate_igst.pdf",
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
            "BillNo:42",
            "ChallanNo:42",
            "DueDays:30",
            "DueDate:31/08/2026",
            "2970.5",
            "26.50",
            "78718.25",
            "82654.00",
            "Round-Off",
            "EightyTwoThousandSixHundredFiftyFourOnly",
            "AuthorisedSignatory",
        ]
        for label in required:
            if compact(label) not in normalized:
                raise AssertionError(f"{path.name}: missing {label!r}")
        if "DreamtBilling" in normalized:
            raise AssertionError(f"{path.name}: contains application branding")
        if "interstate" in path.name:
            if "IGST" not in normalized or "CGST" in normalized or "SGST" in normalized:
                raise AssertionError(f"{path.name}: incorrect interstate tax layout")
        else:
            if "CGST" not in normalized or "SGST" not in normalized:
                raise AssertionError(f"{path.name}: missing same-state tax components")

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
            "tax_layout": "IGST" if "interstate" in path.name else "CGST_SGST",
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
        for label in ["TAXINVOICE", "BillNo:42", "ChallanNo:42", "Round-Off"]:
            if compact(label) not in normalized:
                raise AssertionError(f"{path.name}: missing {label!r}")
        if "DreamtBilling" in normalized:
            raise AssertionError(f"{path.name}: contains application branding")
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
    report = PDF_DIR / "verification_report.json"
    report.write_text(json.dumps(reports, indent=2), encoding="utf-8")
    print(f"Verified {len(reports)} Bill fixtures. Report: {report}")


if __name__ == "__main__":
    main()
