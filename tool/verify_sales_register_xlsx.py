"""Structural verification for the generated Phase 5 Sales Register fixture."""

from __future__ import annotations

import json
import sys
from pathlib import Path

from openpyxl import load_workbook


HEADINGS = [
    "Sr. No.",
    "Bill No.",
    "Bill Date",
    "Party Name",
    "Party GSTIN",
    "Total Taka",
    "Total Metres",
    "Unit",
    "Rate per Unit",
    "Taxable Amount",
    "CGST Amount (2.5%)",
    "SGST Amount (2.5%)",
    "Bill Amount",
    "Status",
    "Remark",
]


def verify(path: Path) -> dict[str, object]:
    workbook = load_workbook(path, data_only=False)
    assert workbook.sheetnames == ["Sales Register"]
    sheet = workbook["Sales Register"]
    assert sheet.sheet_state == "visible"
    assert sheet.max_column == 15
    assert [cell.value for cell in sheet[1]] == HEADINGS
    assert sheet.freeze_panes == "A2"
    assert sheet.auto_filter.ref == "A1:O3"

    assert sheet["A2"].data_type == "n"
    assert sheet["B2"].data_type == "n"
    assert sheet["C2"].is_date
    assert sheet["D2"].data_type == "s"
    assert sheet["E2"].data_type == "s"
    assert sheet["E2"].value == "24ABCDE1234F1Z5"
    for address in ("F2", "G2", "I2", "J2", "K2", "L2", "M2"):
        assert sheet[address].data_type == "n"

    assert sheet["A2"].value == 1
    assert sheet["A3"].value == 2
    assert sheet["B2"].value == 1
    assert sheet["B3"].value == 2
    assert sheet["G2"].value == 2970.5
    assert sheet["I2"].value == 26.5
    assert sheet["J2"].value == 78718.25
    assert sheet["K2"].value == 1967.96
    assert sheet["L2"].value == 1967.96
    assert sheet["M2"].value == 82654
    assert sheet["N2"].value == "Finalised"

    assert sheet["N3"].value == "Cancelled"
    assert sheet["G3"].value == 1234.56
    assert sheet["I3"].value == 26.75
    assert sheet["J3"].value > 0
    assert sheet["K3"].value > 0
    assert sheet["L3"].value > 0
    assert sheet["M3"].value > 0
    assert len(sheet["D3"].value) > 40
    assert len(sheet["O3"].value) > 80

    formulas = [
        cell.coordinate
        for row in sheet.iter_rows()
        for cell in row
        if cell.data_type == "f"
    ]
    assert formulas == []

    for address in ("G2", "I2", "J2", "K2", "L2", "M2"):
        assert "0.00" in sheet[address].number_format
    assert sheet["C2"].number_format == "dd/mm/yyyy"

    return {
        "file": str(path.resolve()),
        "worksheets": workbook.sheetnames,
        "visible_worksheets": [
            item.title for item in workbook.worksheets if item.sheet_state == "visible"
        ],
        "rows": sheet.max_row,
        "columns": sheet.max_column,
        "freeze_panes": sheet.freeze_panes,
        "auto_filter": sheet.auto_filter.ref,
        "formulas": formulas,
        "cancelled_values_retained": True,
        "typed_cells_verified": True,
        "persisted_amounts_verified": True,
    }


def main() -> None:
    source = (
        Path(sys.argv[1])
        if len(sys.argv) > 1
        else Path("output/excel/Dreamt_Billing_Sales_Register_2026-27.xlsx")
    )
    report = verify(source)
    report_path = source.with_name("verification_report.json")
    report_path.write_text(json.dumps(report, indent=2), encoding="utf-8")
    print(json.dumps(report, indent=2))


if __name__ == "__main__":
    main()
