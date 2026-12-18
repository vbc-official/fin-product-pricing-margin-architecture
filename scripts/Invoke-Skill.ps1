<#
.SYNOPSIS
PowerShell runner for standalone skill repository fin-product-pricing-margin-architecture.
#>
[CmdletBinding()]
param(
    [ValidateSet('Info', 'Checklist', 'Template', 'Validate', 'InstallLocal', 'Playbook')]
    [string]$Mode = 'Info',
    [string]$Path = '',
    [string]$TargetDir = '.agents/skills/fin-product-pricing-margin-architecture'
)

$ErrorActionPreference = 'Stop'
$SkillId = '230'
$SkillSlug = 'fin-product-pricing-margin-architecture'
$RepoUrl = 'https://github.com/vbc-official/fin-product-pricing-margin-architecture.git'

$RequiredInputs = @(
    @{ Field = 'Giá vốn chuẩn (Landed Cost / COGS)'; Detail = 'Giá thành sản xuất hoặc giá nhập kho cuối cùng (gồm thuế nhập khẩu, cước vận chuyển quốc tế/nội địa).' },
    @{ Field = 'Danh sách các tầng kênh'; Detail = 'Các kênh dự kiến bán: Bán lẻ trực tiếp (D2C), Sàn TMĐT, Đại lý cấp 1/cấp 2, Chuỗi siêu thị (MT), Khách B2B.' },
    @{ Field = 'Cấu trúc chi phí từng kênh'; Detail = 'Chiết khấu thương mại, phí sàn TMĐT, phí thanh toán, phí trưng bày/listing fee siêu thị, chi phí vận chuyển.' },
    @{ Field = 'Biên lợi nhuận mục tiêu'; Detail = 'Biên lợi nhuận gộp tối thiểu và biên đóng góp ròng (Pocket Margin) doanh nghiệp cần giữ lại ở mỗi kênh.' }
)
$Checklist = @(
    'Bảng kiến trúc giá đa kênh (Multi-Channel Pricing Architecture) từ Giá vốn đến RRP.',
    'Biểu đồ Thác giá (Pocket Price Waterfall) cho từng kênh GT, MT, TMĐT, D2C.',
    'Ma trận phân quyền phê duyệt chiết khấu và ngân sách khuyến mãi tối đa.',
    'Bộ quy tắc kiểm soát xung đột giá giữa các kênh phân phối.'
)

$WorkflowSteps = @(
    @{ Step = 'Chuẩn hóa giá vốn đầu vào và tách thuế GTGT'; Actions = @('Tính đầy đủ Giá vốn nhập kho (Landed Cost) gồm giá mua, vận chuyển, hao hụt và bao bì cơ bản.', 'Quy đổi toàn bộ cấu trúc tính toán về giá chưa VAT để tính biên lợi nhuận chính xác, sau đó mới cộng VAT ra giá niêm yết cho người tiêu dùng.') },
    @{ Step = 'Thiết lập Giá bán lẻ đề xuất (RRP) và Giá sàn tối thiểu'; Actions = @('Tham chiếu giá đối thủ cạnh tranh và mức độ sẵn sàng chi trả (Willingness to Pay) để neo Giá bán lẻ đề xuất (RRP).', 'Xác định Giá sàn (Floor Price) tuyệt đối không được bán thấp hơn nhằm bảo vệ định vị thương hiệu và biên lợi nhuận.') },
    @{ Step = 'Thiết kế Thác giá (Price Waterfall) cho từng kênh phân phối'; Actions = @('Xây dựng bậc thang chiết khấu từ RRP xuống Đại lý cấp 2, Đại lý cấp 1, Nhà phân phối (NPP) sao cho mỗi tầng có biên hấp dẫn.', 'Tính riêng chi phí ẩn của kênh MT (chiết khấu cố định, thưởng doanh số cuối năm, phí hỗ trợ marketing, trả hàng) và kênh TMĐT (phí cố định, phí dịch vụ, voucher, hoàn hủy).') },
    @{ Step = 'Kiểm tra biên lợi nhuận ròng (Pocket Margin) và chống xung đột kênh'; Actions = @('So sánh Pocket Margin thực tế thu về của công ty ở tất cả các kênh để đảm bảo không có kênh nào âm hoặc hút máu kênh khác.', 'Thiết kế quy cách SKU riêng hoặc combo độc quyền cho từng kênh (ví dụ: TMĐT bán combo/size riêng) để tránh so sánh giá trực diện.') },
    @{ Step = 'Ban hành chính sách giá và cơ chế kiểm soát khuyến mãi'; Actions = @('Lập bảng quy định mức chiết khấu tối đa cho phép theo thẩm quyền phê duyệt (Sales, Giám đốc kinh doanh, CFO).', 'Thiết lập cơ chế giám sát giá bán thực tế trên thị trường và chế tài xử lý đại lý bán phá giá.') }
)
$Rules = @(
    'Biên lợi nhuận gộp (Margin %) = (Giá bán thuần - Giá vốn) / Giá bán thuần (KHÁC với Markup % = Lãi gộp / Giá vốn).',
    'Giá bán thuần mục tiêu = Giá vốn / (1 - Biên lợi nhuận mục tiêu %).',
    'Pocket Price = Giá bán niêm yết - Chiết khấu hóa đơn - Chiết khấu ngoài hóa đơn (Rebate, Voucher, Phí sàn, Vận chuyển miễn phí).'
)

switch ($Mode) {
    'Info' {
        [PSCustomObject]@{
            Id = $SkillId
            Slug = $SkillSlug
            Title = 'Xây dựng cấu trúc giá bán và biên lợi nhuận mục tiêu theo tầng kênh'
            Category = 'Tài chính Doanh nghiệp, Dòng tiền & Gọi vốn'
            RequiredInputs = $RequiredInputs.Count
            ChecklistItems = $Checklist.Count
            CloneCommand = "git clone $RepoUrl $TargetDir"
        } | Format-List
    }
    'Checklist' {
        for ($i = 0; $i -lt $Checklist.Count; $i++) {
            Write-Output ("{0}. [ ] {1}" -f ($i + 1), $Checklist[$i])
        }
    }
    'Playbook' {
        Write-Output "Playbook for $SkillSlug ($SkillId)"
        for ($i = 0; $i -lt $WorkflowSteps.Count; $i++) {
            Write-Output ("{0}. {1}" -f ($i + 1), $WorkflowSteps[$i].Step)
            foreach ($act in $WorkflowSteps[$i].Actions) { Write-Output "   - $act" }
        }
        Write-Output "Rules:"
        foreach ($r in $Rules) { Write-Output "  * $r" }
    }
    'Template' {
        $outPath = if ($Path) { $Path } else { "$SkillSlug-input.json" }
        $tpl = [ordered]@{}
        foreach ($item in $RequiredInputs) { $tpl[$item.Field] = '' }
        $tpl | ConvertTo-Json -Depth 4 | Set-Content -Path $outPath -Encoding UTF8
        Write-Output "Created template at $outPath"
    }
    'Validate' {
        if (-not $Path -or -not (Test-Path $Path)) { throw "Provide an existing JSON file via -Path." }
        $payload = Get-Content -Path $Path -Raw -Encoding UTF8 | ConvertFrom-Json
        $missing = @()
        $present = @()
        foreach ($item in $RequiredInputs) {
            $f = $item.Field
            $val = $payload.$f
            if ($null -eq $val -or [string]::IsNullOrWhiteSpace([string]$val)) { $missing += $f } else { $present += $f }
        }
        [PSCustomObject]@{ Skill = $SkillSlug; Ready = ($missing.Count -eq 0); Present = $present; Missing = $missing } | ConvertTo-Json -Depth 4
        if ($missing.Count -gt 0) { exit 2 }
    }
    'InstallLocal' {
        git clone $RepoUrl $TargetDir
    }
}
