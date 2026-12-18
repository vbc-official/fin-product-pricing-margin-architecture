import fs from "node:fs";
import path from "node:path";

export interface SkillInputSpec {
  field: string;
  detail: string;
}

export interface WorkflowStepSpec {
  stepTitle: string;
  actions: string[];
}

export interface SkillSpecification {
  id: string;
  slug: string;
  title: string;
  description: string;
  category: string;
  language: string;
  inputsRequired: SkillInputSpec[];
  workflowSteps: WorkflowStepSpec[];
  rules: string[];
  pitfalls: string[];
  checklist: string[];
}

export interface ValidationSummary {
  slug: string;
  ready: boolean;
  readinessPercent: number;
  presentFields: string[];
  missingFields: string[];
}

export const SKILL_SPEC: SkillSpecification = {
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
};

export function createInputTemplate(): Record<string, string> {
  const template: Record<string, string> = {};
  for (const item of SKILL_SPEC.inputsRequired) {
    template[item.field] = "";
  }
  return template;
}

export function validateSkillInput(payload: Record<string, unknown>): ValidationSummary {
  const presentFields: string[] = [];
  const missingFields: string[] = [];
  for (const item of SKILL_SPEC.inputsRequired) {
    const raw = payload[item.field];
    const hasValue = raw !== undefined && raw !== null && String(raw).trim().length > 0;
    if (hasValue) presentFields.push(item.field);
    else missingFields.push(item.field);
  }
  const total = SKILL_SPEC.inputsRequired.length;
  const readinessPercent = total > 0 ? Math.round((presentFields.length / total) * 1000) / 10 : 100;
  return { slug: SKILL_SPEC.slug, ready: missingFields.length === 0, readinessPercent, presentFields, missingFields };
}

function runCli(): void {
  const args = process.argv.slice(2);
  if (args.includes("--checklist")) {
    console.log(SKILL_SPEC.checklist.map((item, idx) => `${idx + 1}. [ ] ${item}`).join("\n"));
    return;
  }
  const tplIdx = args.indexOf("--template");
  if (tplIdx !== -1 && args[tplIdx + 1]) {
    const outPath = path.resolve(args[tplIdx + 1]);
    fs.writeFileSync(outPath, JSON.stringify(createInputTemplate(), null, 2) + "\n", "utf8");
    console.log("Wrote template:", outPath);
    return;
  }
  const valIdx = args.indexOf("--validate");
  if (valIdx !== -1 && args[valIdx + 1]) {
    const parsed = JSON.parse(fs.readFileSync(path.resolve(args[valIdx + 1]), "utf8")) as Record<string, unknown>;
    const result = validateSkillInput(parsed);
    console.log(JSON.stringify(result, null, 2));
    if (!result.ready) process.exitCode = 2;
    return;
  }
  console.log(JSON.stringify({
    id: SKILL_SPEC.id,
    slug: SKILL_SPEC.slug,
    title: SKILL_SPEC.title,
    category: SKILL_SPEC.category,
    inputs: SKILL_SPEC.inputsRequired.map((x) => x.field),
  }, null, 2));
}

if (process.argv[1] && process.argv[1].endsWith("skill_runner.ts")) {
  runCli();
}
