"""Structural verification for the generated Phase 5 Sales Register fixture."""

from __future__ import annotations

import json
import sys
from pathlib import Path
from xml.etree import ElementTree
from zipfile import ZipFile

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
    "Rate",
    "Taxable Amount",
    "CGST Amount",
    "SGST Amount",
    "Bill Amount",
    "Remark",
]

GST_CONTEXT = "GST: CGST 2.5% + SGST 2.5%"


def verify(path: Path) -> dict[str, object]:
    with ZipFile(path) as package:
        assert package.testzip() is None
        assert package.namelist().count("xl/worksheets/sheet1.xml") == 1
        sheet_xml = package.read("xl/worksheets/sheet1.xml")
        ElementTree.fromstring(sheet_xml)

    workbook = load_workbook(path, data_only=False)
    assert workbook.sheetnames == ["Sales Register"]
    sheet = workbook["Sales Register"]
    assert sheet.sheet_state == "visible"
    assert sheet.max_column == 14
    assert sheet["A1"].value == GST_CONTEXT
    assert [cell.value for cell in sheet[2]] == HEADINGS
    assert sheet.freeze_panes == "A3"
    assert sheet.auto_filter.ref == "A2:N4"

    assert sheet["A3"].data_type == "n"
    assert sheet["B3"].data_type == "n"
    assert sheet["C3"].is_date
    assert sheet["D3"].data_type == "s"
    assert sheet["E3"].data_type == "s"
    assert sheet["E3"].value == "24ABCDE1234F1Z5"
    assert sheet["H3"].data_type == "s"
    assert sheet["H3"].value == "MTR"
    assert sheet["N3"].data_type == "s"
    for address in ("F3", "G3", "I3", "J3", "K3", "L3", "M3"):
        assert sheet[address].data_type == "n"

    assert sheet["A3"].value == 1
    assert sheet["A4"].value == 2
    assert sheet["B3"].value == 1
    assert sheet["B4"].value == 2
    assert sheet["G3"].value == 2970.5
    assert sheet["I3"].value == 26.5
    assert sheet["J3"].value == 78718.25
    assert sheet["K3"].value == 1967.96
    assert sheet["L3"].value == 1967.96
    assert sheet["M3"].value == 82654

    assert sheet["G4"].value == 1234.56
    assert sheet["I4"].value == 26.75
    assert sheet["J4"].value > 0
    assert sheet["K4"].value > 0
    assert sheet["L4"].value > 0
    assert sheet["M4"].value > 0
    assert len(sheet["D4"].value) > 40
    assert len(sheet["N4"].value) > 40
    assert sheet["A4"].fill.fgColor.rgb != sheet["A3"].fill.fgColor.rgb

    formulas = [
        cell.coordinate
        for row in sheet.iter_rows()
        for cell in row
        if cell.data_type == "f"
    ]
    assert formulas == []

    for address in ("F3", "G3", "I3", "J3", "K3", "L3", "M3"):
        assert "0.00" in sheet[address].number_format
    assert sheet["C3"].number_format == "dd/mm/yyyy"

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
        "zip_test": "passed",
        "sheet1_xml_parse": "passed",
        "formulas": formulas,
        "cancelled_values_retained": True,
        "typed_cells_verified": True,
        "persisted_amounts_verified": True,
    }


def main() -> None:
    source = (
        Path(sys.argv[1])
        if len(sys.argv) > 1
        else Path(
            "output/excel/SpeedyBill_Sales_Register_2026-27_2026-08-09.xlsx"
        )
    )
    report = verify(source)
    report_path = source.with_name("verification_report.json")
    report_path.write_text(json.dumps(report, indent=2), encoding="utf-8")
    print(json.dumps(report, indent=2))


if __name__ == "__main__":
    main()
