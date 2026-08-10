"""Verify Phase 6.1 adaptive Challan PDF fixtures."""

from __future__ import annotations

import json
import re
from pathlib import Path

import pdfplumber
from pypdf import PdfReader


ROOT = Path(__file__).resolve().parents[1]
PDF_DIR = ROOT / "output" / "pdf" / "adaptive"
EXPECTED_COUNTS = [1, 5, 12, 13, 18, 24, 25, 30, 36, 37, 47, 48]


def normalize(text: str | None) -> str:
    return " ".join((text or "").split())


def compact(text: str) -> str:
    """Normalize PDF extractor spacing around adjacent positioned text."""
    return re.sub(r"\s+", "", text)


def expected_blocks(taka_count: int) -> int:
    if not 1 <= taka_count <= 48:
        raise ValueError(f"Invalid taka count: {taka_count}")
    return (taka_count + 11) // 12


def _verify_page(path: Path) -> tuple[PdfReader, float, float]:
    reader = PdfReader(path)
    if len(reader.pages) != 1:
        raise AssertionError(f"{path.name}: expected one page, got {len(reader.pages)}")
    media = reader.pages[0].mediabox
    width = float(media.width)
    height = float(media.height)
    if abs(width - 595.27559) > 0.02 or abs(height - 841.88976) > 0.02:
        raise AssertionError(f"{path.name}: not A4 ({width} x {height})")
    return reader, width, height


def _assert_no_significant_word_overlap(path: Path, words: list[dict]) -> None:
    for index, first in enumerate(words):
        first_width = first["x1"] - first["x0"]
        first_height = first["bottom"] - first["top"]
        first_area = first_width * first_height
        if first_area <= 0:
            continue
        for second in words[index + 1 :]:
            if second["top"] >= first["bottom"] or second["bottom"] <= first["top"]:
                continue
            if second["x0"] >= first["x1"] or second["x1"] <= first["x0"]:
                continue
            overlap_width = min(first["x1"], second["x1"]) - max(
                first["x0"], second["x0"]
            )
            overlap_height = min(first["bottom"], second["bottom"]) - max(
                first["top"], second["top"]
            )
            second_area = (second["x1"] - second["x0"]) * (
                second["bottom"] - second["top"]
            )
            overlap_area = overlap_width * overlap_height
            if overlap_area > min(first_area, second_area) * 0.35:
                raise AssertionError(
                    f"{path.name}: overlapping text "
                    f"{first['text']!r} and {second['text']!r}"
                )


def verify_fixture(path: Path, taka_count: int) -> dict[str, object]:
    _, width, height = _verify_page(path)
    with pdfplumber.open(path) as document:
        page = document.pages[0]
        half = page.height / 2
        top_text = normalize(page.crop((0, 0, page.width, half)).extract_text())
        bottom_text = normalize(
            page.crop((0, half, page.width, page.height)).extract_text()
        )
        top_compact = compact(top_text)
        bottom_compact = compact(bottom_text)
        block_count = expected_blocks(taka_count)

        required = [
            "DELIVERYCHALLAN",
            "CHALLANNO.42",
            f"TotalTaka:{taka_count}",
            "TotalMetres:",
            "NODYEINGGUARANTEE",
            "JAYTEX",
            "REMARK",
            "Buyer'sSign",
            "CheckedBy",
            "AuthoriseSignatory",
        ]
        for label in required:
            if label not in top_compact or label not in bottom_compact:
                raise AssertionError(f"{path.name}: missing {label!r} in a copy")

        for copy_name, copy_text in [("top", top_text), ("bottom", bottom_text)]:
            for number in range(1, taka_count + 1):
                taka = f"{number:04d}"
                if taka not in copy_text:
                    raise AssertionError(
                        f"{path.name}: Taka {taka} missing from {copy_name} copy"
                    )
            if compact(copy_text).count("TakaNo.") != block_count:
                raise AssertionError(
                    f"{path.name}: {copy_name} copy does not contain exactly "
                    f"{block_count} displayed block headers"
                )
            if compact(copy_text).count("Subtotal") != block_count:
                raise AssertionError(
                    f"{path.name}: {copy_name} copy does not contain exactly "
                    f"{block_count} block subtotals"
                )

        if top_compact != bottom_compact:
            raise AssertionError(f"{path.name}: top and bottom copies differ")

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
        _assert_no_significant_word_overlap(path, words)

        return {
            "file": path.name,
            "pages": 1,
            "width": width,
            "height": height,
            "taka_count": taka_count,
            "blocks_per_copy": block_count,
            "copies_identical": True,
            "leading_zero_taka_preserved": True,
            "text_within_page_bounds": True,
            "significant_word_overlap": False,
        }


def main() -> None:
    reports = [
        verify_fixture(PDF_DIR / f"challan_{count:02d}_taka.pdf", count)
        for count in EXPECTED_COUNTS
    ]
    reports.append(
        verify_fixture(PDF_DIR / "challan_30_taka_long_content.pdf", 30)
    )
    reports.append(verify_fixture(PDF_DIR / "challan_48_taka_reference.pdf", 48))
    report_path = PDF_DIR / "verification_report.json"
    report_path.write_text(json.dumps(reports, indent=2), encoding="utf-8")
    print(f"Verified {len(reports)} adaptive fixtures. Report: {report_path}")


if __name__ == "__main__":
    main()
