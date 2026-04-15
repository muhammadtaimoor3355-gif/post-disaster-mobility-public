"""
parse_ipums_ddi.py

Parse an IPUMS DDI 2.5 codebook (XML) and emit a tidy variable dictionary.

Background
----------
IPUMS ships fixed-width data extracts with a companion DDI XML codebook that
names every variable, its location in the fixed-width record, its label, type,
and the value labels that apply. Working with the microdata in Stata or
Python is a lot easier with a one-table summary of that codebook. This script
produces one.

Written for the HUD-funded post-hurricane residential mobility study
(PI: Dr. Fayola Jacobs, University of Minnesota).

Author:  Muhammad Taimoor Hayat
ORCID:   0009-0001-7373-8749
Python:  3.10+
Depends: lxml >= 4.9, pandas >= 1.5

Usage
-----
    python parse_ipums_ddi.py path/to/usa_00002.xml
    python parse_ipums_ddi.py path/to/usa_00002.xml --output variables.csv
    python parse_ipums_ddi.py path/to/usa_00002.xml --labels value_labels.csv
"""

from __future__ import annotations

import argparse
import sys
from pathlib import Path

import pandas as pd
from lxml import etree

# IPUMS DDI 2.5 namespace. Present in every codebook we have seen.
NS = {"ddi": "ddi:codebook:2_5"}


def _load_ddi(path: Path) -> etree._Element:
    """Parse the DDI XML file and return the root element."""
    if not path.exists():
        raise FileNotFoundError(f"DDI file not found: {path}")
    tree = etree.parse(str(path))
    return tree.getroot()


def _text(elem: etree._Element | None) -> str:
    """Return stripped text from an element, or empty string if missing."""
    if elem is None or elem.text is None:
        return ""
    return elem.text.strip()


def extract_variables(root: etree._Element) -> pd.DataFrame:
    """Return one row per variable with name, label, type, position, width."""
    records = []
    for var in root.iterfind(".//ddi:var", NS):
        loc = var.find("ddi:location", NS)
        fmt = var.find("ddi:varFormat", NS)
        labl = var.find("ddi:labl", NS)
        n_cats = len(var.findall("ddi:catgry", NS))

        records.append(
            {
                "name": var.get("name", ""),
                "label": _text(labl),
                "type": fmt.get("type", "") if fmt is not None else "",
                "start_pos": int(loc.get("StartPos", 0)) if loc is not None else 0,
                "end_pos": int(loc.get("EndPos", 0)) if loc is not None else 0,
                "width": int(loc.get("width", 0)) if loc is not None else 0,
                "n_value_labels": n_cats,
            }
        )
    df = pd.DataFrame.from_records(records)
    if df.empty:
        return df
    return df.sort_values("start_pos").reset_index(drop=True)


def extract_value_labels(root: etree._Element) -> pd.DataFrame:
    """Return long-format value labels: one row per (variable, code, label)."""
    records = []
    for var in root.iterfind(".//ddi:var", NS):
        name = var.get("name", "")
        for cat in var.findall("ddi:catgry", NS):
            records.append(
                {
                    "variable": name,
                    "code": _text(cat.find("ddi:catValu", NS)),
                    "label": _text(cat.find("ddi:labl", NS)),
                }
            )
    return pd.DataFrame.from_records(records)


def main(argv: list[str] | None = None) -> int:
    parser = argparse.ArgumentParser(description=__doc__.split("\n\n")[0])
    parser.add_argument("ddi_path", type=Path, help="Path to IPUMS DDI XML file")
    parser.add_argument("--output", type=Path, help="Write variables CSV to this path")
    parser.add_argument("--labels", type=Path, help="Write value labels CSV to this path")
    args = parser.parse_args(argv)

    root = _load_ddi(args.ddi_path)
    variables = extract_variables(root)
    labels = extract_value_labels(root)

    print(f"Parsed {len(variables)} variables and {len(labels)} value-label rows")
    print(f"Record width (max end_pos): {variables['end_pos'].max() if not variables.empty else 0}")
    print()
    print("First 15 variables:")
    print(variables.head(15).to_string(index=False))

    if args.output is not None:
        variables.to_csv(args.output, index=False)
        print(f"\nWrote variables to {args.output}")
    if args.labels is not None:
        labels.to_csv(args.labels, index=False)
        print(f"Wrote value labels to {args.labels}")

    return 0


if __name__ == "__main__":
    sys.exit(main())
