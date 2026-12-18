#!/usr/bin/env bash
set -euo pipefail

SKILL_ID="230"
SKILL_SLUG="fin-product-pricing-margin-architecture"
REPO_URL="https://github.com/vbc-official/fin-product-pricing-margin-architecture.git"
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

show_help() {
  cat <<EOF
Usage: bash scripts/quickstart.sh [--info | --inputs | --checklist | --template FILE | --validate FILE | --install DIR]
Skill: [${SKILL_ID}] ${SKILL_SLUG}
EOF
}

show_info() {
  printf 'Skill ID: %s\n' "${SKILL_ID}"
  printf 'Slug:     %s\n' "${SKILL_SLUG}"
  printf 'Repo:     %s\n' "${REPO_URL}"
}

show_inputs() {
  printf 'Required inputs for %s:\n' "${SKILL_SLUG}"
  printf '  - %s: %s\n' "Giá vốn chuẩn (Landed Cost / COGS)" "Giá thành sản xuất hoặc giá nhập kho cuối cùng (gồm thuế nhập khẩu, cước vận chuyển quốc tế/nội địa)."
  printf '  - %s: %s\n' "Danh sách các tầng kênh" "Các kênh dự kiến bán: Bán lẻ trực tiếp (D2C), Sàn TMĐT, Đại lý cấp 1/cấp 2, Chuỗi siêu thị (MT), Khách B2B."
  printf '  - %s: %s\n' "Cấu trúc chi phí từng kênh" "Chiết khấu thương mại, phí sàn TMĐT, phí thanh toán, phí trưng bày/listing fee siêu thị, chi phí vận chuyển."
  printf '  - %s: %s\n' "Biên lợi nhuận mục tiêu" "Biên lợi nhuận gộp tối thiểu và biên đóng góp ròng (Pocket Margin) doanh nghiệp cần giữ lại ở mỗi kênh."
}

show_checklist() {
  printf 'Verification checklist for %s:\n' "${SKILL_SLUG}"
  printf '%s\n' "1. [ ] Bảng kiến trúc giá đa kênh (Multi-Channel Pricing Architecture) từ Giá vốn đến RRP."
  printf '%s\n' "2. [ ] Biểu đồ Thác giá (Pocket Price Waterfall) cho từng kênh GT, MT, TMĐT, D2C."
  printf '%s\n' "3. [ ] Ma trận phân quyền phê duyệt chiết khấu và ngân sách khuyến mãi tối đa."
  printf '%s\n' "4. [ ] Bộ quy tắc kiểm soát xung đột giá giữa các kênh phân phối."
}

MODE="${1:---info}"
case "${MODE}" in
  --help|-h) show_help ;;
  --info) show_info ;;
  --inputs) show_inputs ;;
  --checklist) show_checklist ;;
  --template)
    OUT_FILE="${2:-input-template.json}"
    if command -v python >/dev/null 2>&1; then python "${SCRIPT_DIR}/run_skill.py" --template "${OUT_FILE}"; else node "${SCRIPT_DIR}/validate_skill.js" --template "${OUT_FILE}"; fi
    ;;
  --validate)
    IN_FILE="${2:?Missing input JSON file path}"
    if command -v python >/dev/null 2>&1; then python "${SCRIPT_DIR}/run_skill.py" --validate "${IN_FILE}"; else node "${SCRIPT_DIR}/validate_skill.js" --validate "${IN_FILE}"; fi
    ;;
  --install)
    TARGET_DIR="${2:-.agents/skills/${SKILL_SLUG}}"
    git clone "${REPO_URL}" "${TARGET_DIR}"
    ;;
  *)
    show_help
    exit 1
    ;;
esac
