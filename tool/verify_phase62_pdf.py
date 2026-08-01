"""Verify Phase 6.2 client-logo and fallback PDF fixtures."""

from __future__ import annotations

import json
import re
from pathlib import Path

import pdfplumber
from pypdf import PdfReader


ROOT = Path(__file__).resolve().parents[1]
PDF_DIR = ROOT / "output" / "pdf" / "phase62"
FIXTURES = {
    "challan_transparent_logo_48.pdf": (2, True),
    "challan_long_content_logo_30.pdf": (2, True),
    "challan_no_logo_48.pdf": (0, True),
    "bill_company_logo.pdf": (1, False),
    "bill_long_content_logo.pdf": (1, False),
    "bill_no_logo.pdf": (0, False),
}


def compact(value: str | None) -> str:
    return re.sub(r"\s+", "", value or "")


def verify(path: Path, expected_images: int, is_challan: bool) -> dict[str, object]:
    reader = PdfReader(path)
    if len(reader.pages) != 1:
        raise AssertionError(f"{path.name}: expected one page")
    media = reader.pages[0].mediabox
    width, height = float(media.width), float(media.height)
    if abs(width - 595.27559) > 0.02 or abs(height - 841.88976) > 0.02:
        raise AssertionError(f"{path.name}: expected A4, got {width} x {height}")

    with pdfplumber.open(path) as document:
        page = document.pages[0]
        if len(page.images) != expected_images:
            raise AssertionError(
                f"{path.name}: expected {expected_images} logo draws, "
                f"got {len(page.images)}"
            )
        ratios = []
        for item in page.images:
            image_width = item["x1"] - item["x0"]
            image_height = item["y1"] - item["y0"]
            ratios.append(round(image_width / image_height, 4))
            if abs(image_width / image_height - 2.5) > 0.01:
                raise AssertionError(f"{path.name}: logo aspect ratio changed")
        words = page.extract_words()
        if not words:
            raise AssertionError(f"{path.name}: no extractable text")
        for word in words:
            if (
                word["x0"] < -0.1
                or word["x1"] > page.width + 0.1
                or word["top"] < -0.1
                or word["bottom"] > page.height + 0.1
            ):
                raise AssertionError(
                    f"{path.name}: text outside page: {word['text']!r}"
                )
        text = compact(page.extract_text())
        for required in ["JAYTEX", "42"]:
            if required not in text:
                raise AssertionError(f"{path.name}: missing {required}")
        copies_identical = None
        if is_challan:
            half = page.height / 2
            top = compact(page.crop((0, 0, page.width, half)).extract_text())
            bottom = compact(
                page.crop((0, half, page.width, page.height)).extract_text()
            )
            copies_identical = top == bottom
            if not copies_identical:
                raise AssertionError(f"{path.name}: Challan copies differ")

    return {
        "file": path.name,
        "pages": 1,
        "a4": True,
        "logo_draws": expected_images,
        "logo_aspect_ratios": ratios,
        "copies_identical": copies_identical,
        "text_within_page": True,
    }


def main() -> None:
    report = [
        verify(PDF_DIR / name, image_count, is_challan)
        for name, (image_count, is_challan) in FIXTURES.items()
    ]
    destination = PDF_DIR / "verification_report.json"
    destination.write_text(json.dumps(report, indent=2), encoding="utf-8")
    print(f"Verified {len(report)} Phase 6.2 PDF fixtures: {destination}")


if __name__ == "__main__":
    main()
