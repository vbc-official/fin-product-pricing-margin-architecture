#!/usr/bin/env python3
"""Python runner and input validator for fin-product-pricing-margin-architecture."""

import argparse
import json
import sys
from pathlib import Path
from typing import Any, Dict, List

SKILL_SPEC: Dict[str, Any] = json.loads(r"""{
  "id": "230",
  "slug": "fin-product-pricing-margin-architecture",
  "title": "Xây dựng cấu trúc giá bán và biên lợi nhuận mục tiêu theo tầng kênh",
  "description": "Thiết kế hệ thống giá bán đa tầng (Pricing Waterfall) từ giá vốn sản xuất/nhập khẩu đến giá bán lẻ niêm yết (RRP), đảm bảo biên lợi nhuận ròng mục tiêu qua từng kênh phân phối (GT, MT, TMĐT, B2B) mà không xung đột giá.",
  "category": "Tài chính Doanh nghiệp, Dòng tiền & Gọi vốn",
  "language": "vi",
  "nd30Compliant": false,
  "inputsRequired": [
    {
      "field": "Giá vốn chuẩn (Landed Cost / COGS)",
      "detail": "Giá thành sản xuất hoặc giá nhập kho cuối cùng (gồm thuế nhập khẩu, cước vận chuyển quốc tế/nội địa)."
    },
    {
      "field": "Danh sách các tầng kênh",
      "detail": "Các kênh dự kiến bán: Bán lẻ trực tiếp (D2C), Sàn TMĐT, Đại lý cấp 1/cấp 2, Chuỗi siêu thị (MT), Khách B2B."
    },
    {
      "field": "Cấu trúc chi phí từng kênh",
      "detail": "Chiết khấu thương mại, phí sàn TMĐT, phí thanh toán, phí trưng bày/listing fee siêu thị, chi phí vận chuyển."
    },
    {
      "field": "Biên lợi nhuận mục tiêu",
      "detail": "Biên lợi nhuận gộp tối thiểu và biên đóng góp ròng (Pocket Margin) doanh nghiệp cần giữ lại ở mỗi kênh."
    }
  ],
  "workflowSteps": [
    {
      "stepTitle": "Chuẩn hóa giá vốn đầu vào và tách thuế GTGT",
      "actions": [
        "Tính đầy đủ Giá vốn nhập kho (Landed Cost) gồm giá mua, vận chuyển, hao hụt và bao bì cơ bản.",
        "Quy đổi toàn bộ cấu trúc tính toán về giá chưa VAT để tính biên lợi nhuận chính xác, sau đó mới cộng VAT ra giá niêm yết cho người tiêu dùng."
      ]
    },
    {
      "stepTitle": "Thiết lập Giá bán lẻ đề xuất (RRP) và Giá sàn tối thiểu",
      "actions": [
        "Tham chiếu giá đối thủ cạnh tranh và mức độ sẵn sàng chi trả (Willingness to Pay) để neo Giá bán lẻ đề xuất (RRP).",
        "Xác định Giá sàn (Floor Price) tuyệt đối không được bán thấp hơn nhằm bảo vệ định vị thương hiệu và biên lợi nhuận."
      ]
    },
    {
      "stepTitle": "Thiết kế Thác giá (Price Waterfall) cho từng kênh phân phối",
      "actions": [
        "Xây dựng bậc thang chiết khấu từ RRP xuống Đại lý cấp 2, Đại lý cấp 1, Nhà phân phối (NPP) sao cho mỗi tầng có biên hấp dẫn.",
        "Tính riêng chi phí ẩn của kênh MT (chiết khấu cố định, thưởng doanh số cuối năm, phí hỗ trợ marketing, trả hàng) và kênh TMĐT (phí cố định, phí dịch vụ, voucher, hoàn hủy)."
      ]
    },
    {
      "stepTitle": "Kiểm tra biên lợi nhuận ròng (Pocket Margin) và chống xung đột kênh",
      "actions": [
        "So sánh Pocket Margin thực tế thu về của công ty ở tất cả các kênh để đảm bảo không có kênh nào âm hoặc hút máu kênh khác.",
        "Thiết kế quy cách SKU riêng hoặc combo độc quyền cho từng kênh (ví dụ: TMĐT bán combo/size riêng) để tránh so sánh giá trực diện."
      ]
    },
    {
      "stepTitle": "Ban hành chính sách giá và cơ chế kiểm soát khuyến mãi",
      "actions": [
        "Lập bảng quy định mức chiết khấu tối đa cho phép theo thẩm quyền phê duyệt (Sales, Giám đốc kinh doanh, CFO).",
        "Thiết lập cơ chế giám sát giá bán thực tế trên thị trường và chế tài xử lý đại lý bán phá giá."
      ]
    }
  ],
  "rules": [
    "Biên lợi nhuận gộp (Margin %) = (Giá bán thuần - Giá vốn) / Giá bán thuần (KHÁC với Markup % = Lãi gộp / Giá vốn).",
    "Giá bán thuần mục tiêu = Giá vốn / (1 - Biên lợi nhuận mục tiêu %).",
    "Pocket Price = Giá bán niêm yết - Chiết khấu hóa đơn - Chiết khấu ngoài hóa đơn (Rebate, Voucher, Phí sàn, Vận chuyển miễn phí)."
  ],
  "pitfalls": [
    "Nhầm lẫn giữa Markup (cộng thêm % trên giá vốn) và Margin (tỷ lệ lãi trên giá bán), dẫn đến hụt biên lợi nhuận nghiêm trọng.",
    "Cộng dồn khuyến mãi (Stacking Discounts): cho phép dùng đồng thời chiết khấu đại lý + mã giảm giá sàn + freeship mà không đặt trần tổng chiết khấu.",
    "Tính biên lợi nhuận trên giá đã bao gồm VAT 8-10%, làm sai lệch kết quả thực tế."
  ],
  "checklist": [
    "Bảng kiến trúc giá đa kênh (Multi-Channel Pricing Architecture) từ Giá vốn đến RRP.",
    "Biểu đồ Thác giá (Pocket Price Waterfall) cho từng kênh GT, MT, TMĐT, D2C.",
    "Ma trận phân quyền phê duyệt chiết khấu và ngân sách khuyến mãi tối đa.",
    "Bộ quy tắc kiểm soát xung đột giá giữa các kênh phân phối."
  ]
}""")


def build_template() -> Dict[str, str]:
    """Create starter JSON keyed by every required field."""
    return {item["field"]: "" for item in SKILL_SPEC["inputsRequired"]}


def validate_payload(payload: Dict[str, Any]) -> Dict[str, Any]:
    """Validate input JSON against required fields."""
    missing: List[str] = []
    present: List[str] = []
    for item in SKILL_SPEC["inputsRequired"]:
        field = item["field"]
        val = payload.get(field)
        if val is None or (isinstance(val, str) and not val.strip()):
            missing.append(field)
        else:
            present.append(field)
    total = len(SKILL_SPEC["inputsRequired"])
    score = round((len(present) / total) * 100, 1) if total else 100.0
    return {
        "skill": SKILL_SPEC["slug"],
        "ready": len(missing) == 0,
        "readinessPercent": score,
        "presentFields": present,
        "missingFields": missing,
    }


def render_runbook(payload: Dict[str, Any]) -> str:
    """Render structured Markdown runbook from supplied inputs."""
    lines = [
        f"# Runbook: [{SKILL_SPEC['id']}] {SKILL_SPEC['title']}",
        f"- Category: {SKILL_SPEC['category']}",
        "",
        "## Provided Inputs",
    ]
    for item in SKILL_SPEC["inputsRequired"]:
        field = item["field"]
        lines.append(f"- **{field}**: {payload.get(field, '<missing>')}")
    lines.append("")
    lines.append("## Workflow Steps")
    for idx, step in enumerate(SKILL_SPEC["workflowSteps"], start=1):
        lines.append(f"{idx}. **{step['stepTitle']}**")
        for act in step["actions"]:
            lines.append(f"   - {act}")
    lines.append("")
    lines.append("## Checklist")
    for chk in SKILL_SPEC["checklist"]:
        lines.append(f"- [ ] {chk}")
    return "\n".join(lines)


def main() -> int:
    parser = argparse.ArgumentParser(description=f"Runner for {SKILL_SPEC['slug']}")
    parser.add_argument("--info", action="store_true")
    parser.add_argument("--checklist", action="store_true")
    parser.add_argument("--template", metavar="FILE")
    parser.add_argument("--validate", metavar="FILE")
    parser.add_argument("--runbook", metavar="FILE")
    args = parser.parse_args()

    if args.template:
        out_path = Path(args.template)
        out_path.write_text(json.dumps(build_template(), indent=2, ensure_ascii=False) + "\n", encoding="utf-8")
        print(f"Wrote starter input template to {out_path}")
        return 0
    if args.validate:
        data = json.loads(Path(args.validate).read_text(encoding="utf-8"))
        report = validate_payload(data)
        print(json.dumps(report, indent=2, ensure_ascii=False))
        return 0 if report["ready"] else 2
    if args.runbook:
        data = json.loads(Path(args.runbook).read_text(encoding="utf-8"))
        print(render_runbook(data))
        return 0
    if args.checklist:
        for idx, chk in enumerate(SKILL_SPEC["checklist"], start=1):
            print(f"{idx}. [ ] {chk}")
        return 0

    print(json.dumps({
        "id": SKILL_SPEC["id"],
        "slug": SKILL_SPEC["slug"],
        "title": SKILL_SPEC["title"],
        "category": SKILL_SPEC["category"],
        "requiredInputCount": len(SKILL_SPEC["inputsRequired"]),
        "workflowStepCount": len(SKILL_SPEC["workflowSteps"]),
    }, indent=2, ensure_ascii=False))
    return 0


if __name__ == "__main__":
    sys.exit(main())
