# Xây dựng cấu trúc giá bán và biên lợi nhuận mục tiêu theo tầng kênh

> **Nhóm chuyên môn:** Tài chính Doanh nghiệp, Dòng tiền & Gọi vốn | **Kho độc lập:** `vbc-official/fin-product-pricing-margin-architecture` | **Giấy phép:** MIT

Thiết kế hệ thống giá bán đa tầng (Pricing Waterfall) từ giá vốn sản xuất/nhập khẩu đến giá bán lẻ niêm yết (RRP), đảm bảo biên lợi nhuận ròng mục tiêu qua từng kênh phân phối (GT, MT, TMĐT, B2B) mà không xung đột giá.

---

## 1. Chức năng cốt lõi của Skill

Skill này giúp AI Agent và người dùng thực hiện trọn vẹn nghiệp vụ **Xây dựng cấu trúc giá bán và biên lợi nhuận mục tiêu theo tầng kênh** theo quy trình chuẩn hóa:
1. **Kiểm tra & thu thập đủ đầu vào bắt buộc:** Tự động rà soát 4 trường dữ liệu đầu vào trước khi xử lý.
2. **Thực thi theo quy trình 5 bước chuẩn:** Dẫn dắt từng bước từ phân tích điều kiện, áp dụng căn cứ pháp lý đến hoàn thiện hồ sơ/kết quả đầu ra.
3. **Kiểm soát rủi ro & nghiệm thu:** Áp dụng các quy tắc kiểm soát bắt buộc, cảnh báo lỗi thường gặp và xuất checklist nghiệm thu 4 điểm.

## 2. Khi nào kích hoạt & Câu lệnh gọi mẫu

- Doanh nghiệp mở rộng sang nhiều kênh phân phối mới (Đại lý, Siêu thị MT, Sàn TMĐT, Cộng tác viên) và cần bảng giá chuẩn.
- Xảy ra tình trạng các kênh bán phá giá lẫn nhau, hoặc bán chạy trên sàn TMĐT nhưng tổng kết cuối tháng lại lỗ vì phí sàn và khuyến mãi.
- Chuẩn bị ra mắt dòng sản phẩm mới và cần định giá dựa trên giá trị kết hợp bảo vệ biên lợi nhuận gộp.

**Ví dụ câu lệnh gọi AI Agent (Prompt mẫu):**
- *"Áp dụng skill `fin-product-pricing-margin-architecture` để thực hiện: Xây dựng cấu trúc giá bán và biên lợi nhuận mục tiêu theo tầng kênh."*
- *"Kiểm tra dữ liệu đầu vào và lập checklist nghiệm thu cho nghiệp vụ Xây dựng cấu trúc giá bán và biên lợi nhuận mục tiêu theo tầng kênh."*
- *"Hướng dẫn chi tiết từng bước và cảnh báo lỗi thường gặp khi làm Xây dựng cấu trúc giá bán và biên lợi nhuận mục tiêu theo tầng kênh."*

## 3. Căn cứ pháp lý & Chuẩn nghiệp vụ

- Luật Giá 2023 và Luật Cạnh tranh về nguyên tắc tự định giá, niêm yết giá và chống bán phá giá nội bộ không lành mạnh.
- Luật Thuế GTGT hiện hành (phân biệt giá đã gồm VAT và chưa VAT khi tính biên lợi nhuận).
- Nguyên tắc quản trị kênh phân phối (Channel Margin Architecture) và Pocket Price Waterfall.

## 4. Dữ liệu đầu vào cần chuẩn bị

| Trường dữ liệu | Mô tả & Yêu cầu cụ thể |
| :--- | :--- |
| **Giá vốn chuẩn (Landed Cost / COGS)** | Giá thành sản xuất hoặc giá nhập kho cuối cùng (gồm thuế nhập khẩu, cước vận chuyển quốc tế/nội địa). |
| **Danh sách các tầng kênh** | Các kênh dự kiến bán: Bán lẻ trực tiếp (D2C), Sàn TMĐT, Đại lý cấp 1/cấp 2, Chuỗi siêu thị (MT), Khách B2B. |
| **Cấu trúc chi phí từng kênh** | Chiết khấu thương mại, phí sàn TMĐT, phí thanh toán, phí trưng bày/listing fee siêu thị, chi phí vận chuyển. |
| **Biên lợi nhuận mục tiêu** | Biên lợi nhuận gộp tối thiểu và biên đóng góp ròng (Pocket Margin) doanh nghiệp cần giữ lại ở mỗi kênh. |

**Mẫu JSON đầu vào (`input.json`):**
```json
{
  "Giá vốn chuẩn (Landed Cost / COGS)": "<Giá thành sản xuất hoặc giá nhập kho cuối cùng (>",
  "Danh sách các tầng kênh": "<Các kênh dự kiến bán: Bán lẻ trực tiếp (D2C), Sà>",
  "Cấu trúc chi phí từng kênh": "<Chiết khấu thương mại, phí sàn TMĐT, phí thanh t>",
  "Biên lợi nhuận mục tiêu": "<Biên lợi nhuận gộp tối thiểu và biên đóng góp rò>"
}
```

## 5. Quy trình thực hiện chi tiết từng bước

### Bước 1: Chuẩn hóa giá vốn đầu vào và tách thuế GTGT
  - Tính đầy đủ Giá vốn nhập kho (Landed Cost) gồm giá mua, vận chuyển, hao hụt và bao bì cơ bản.
  - Quy đổi toàn bộ cấu trúc tính toán về giá chưa VAT để tính biên lợi nhuận chính xác, sau đó mới cộng VAT ra giá niêm yết cho người tiêu dùng.

### Bước 2: Thiết lập Giá bán lẻ đề xuất (RRP) và Giá sàn tối thiểu
  - Tham chiếu giá đối thủ cạnh tranh và mức độ sẵn sàng chi trả (Willingness to Pay) để neo Giá bán lẻ đề xuất (RRP).
  - Xác định Giá sàn (Floor Price) tuyệt đối không được bán thấp hơn nhằm bảo vệ định vị thương hiệu và biên lợi nhuận.

### Bước 3: Thiết kế Thác giá (Price Waterfall) cho từng kênh phân phối
  - Xây dựng bậc thang chiết khấu từ RRP xuống Đại lý cấp 2, Đại lý cấp 1, Nhà phân phối (NPP) sao cho mỗi tầng có biên hấp dẫn.
  - Tính riêng chi phí ẩn của kênh MT (chiết khấu cố định, thưởng doanh số cuối năm, phí hỗ trợ marketing, trả hàng) và kênh TMĐT (phí cố định, phí dịch vụ, voucher, hoàn hủy).

### Bước 4: Kiểm tra biên lợi nhuận ròng (Pocket Margin) và chống xung đột kênh
  - So sánh Pocket Margin thực tế thu về của công ty ở tất cả các kênh để đảm bảo không có kênh nào âm hoặc hút máu kênh khác.
  - Thiết kế quy cách SKU riêng hoặc combo độc quyền cho từng kênh (ví dụ: TMĐT bán combo/size riêng) để tránh so sánh giá trực diện.

### Bước 5: Ban hành chính sách giá và cơ chế kiểm soát khuyến mãi
  - Lập bảng quy định mức chiết khấu tối đa cho phép theo thẩm quyền phê duyệt (Sales, Giám đốc kinh doanh, CFO).
  - Thiết lập cơ chế giám sát giá bán thực tế trên thị trường và chế tài xử lý đại lý bán phá giá.

## 6. Công thức, Định mức & Quy tắc kiểm soát

- Biên lợi nhuận gộp (Margin %) = (Giá bán thuần - Giá vốn) / Giá bán thuần (KHÁC với Markup % = Lãi gộp / Giá vốn).
- Giá bán thuần mục tiêu = Giá vốn / (1 - Biên lợi nhuận mục tiêu %).
- Pocket Price = Giá bán niêm yết - Chiết khấu hóa đơn - Chiết khấu ngoài hóa đơn (Rebate, Voucher, Phí sàn, Vận chuyển miễn phí).

## 7. Lỗi thường gặp & Checklist nghiệm thu

### Lỗi thực tế cần tránh
- [!] Nhầm lẫn giữa Markup (cộng thêm % trên giá vốn) và Margin (tỷ lệ lãi trên giá bán), dẫn đến hụt biên lợi nhuận nghiêm trọng.
- [!] Cộng dồn khuyến mãi (Stacking Discounts): cho phép dùng đồng thời chiết khấu đại lý + mã giảm giá sàn + freeship mà không đặt trần tổng chiết khấu.
- [!] Tính biên lợi nhuận trên giá đã bao gồm VAT 8-10%, làm sai lệch kết quả thực tế.

### Checklist đầu ra bắt buộc
- [ ] Bảng kiến trúc giá đa kênh (Multi-Channel Pricing Architecture) từ Giá vốn đến RRP.
- [ ] Biểu đồ Thác giá (Pocket Price Waterfall) cho từng kênh GT, MT, TMĐT, D2C.
- [ ] Ma trận phân quyền phê duyệt chiết khấu và ngân sách khuyến mãi tối đa.
- [ ] Bộ quy tắc kiểm soát xung đột giá giữa các kênh phân phối.

## 8. Hướng dẫn Cài đặt & Cấu trúc Kho

### Cài đặt trực tiếp vào dự án / công cụ AI
```bash
git clone https://github.com/vbc-official/fin-product-pricing-margin-architecture.git
```

- **Antigravity Plugin:** chép thư mục này vào `%USERPROFILE%\.gemini\config\plugins\fin-product-pricing-margin-architecture` (Windows) hoặc `~/.gemini/config/plugins/fin-product-pricing-margin-architecture` (macOS/Linux).
- **Standalone Skill (Antigravity / Claude Code / Codex / Cursor / Gemini CLI):** chép `skills/fin-product-pricing-margin-architecture/` vào `.agents/skills/fin-product-pricing-margin-architecture` hoặc `.claude/skills/fin-product-pricing-margin-architecture`.

### Cấu trúc tệp trong Repository
```text
fin-product-pricing-margin-architecture/
├── SKILL.md                              # Hướng dẫn chuẩn cho AI Agent (YAML + 6 mục)
├── skills/fin-product-pricing-margin-architecture/SKILL.md         # Bản tương thích Plugin/Agents
├── plugin.json                           # Metadata Antigravity Plugin
├── README.md                             # Tài liệu hướng dẫn đầy đủ
└── assets/icon.svg
```

## Giấy phép

MIT License - Copyright (c) 2026 Vietnam Enterprise Community Development Co., Ltd. (VBC).
