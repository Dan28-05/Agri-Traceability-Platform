# Đóng góp cho Backend

1. Đọc [AGENTS.md](../../AGENTS.md), [chính sách thay đổi](../../.aidlc/policies/approval-gates.md) và [hợp đồng dùng chung](../api/api-contracts.md). Dùng branch riêng cho thay đổi.
2. Với API, ghi ảnh hưởng lên FE và consumer khác. Với PostgreSQL, nêu DB sở hữu, cách áp dụng và phục hồi. Với role hoặc quyền, đưa ví dụ được phép và bị từ chối.
3. Chạy các kiểm tra tương ứng trong [hướng dẫn test](testing-guide.md). Ghi lệnh, kết quả và lý do nếu kiểm tra chưa chạy. Cập nhật tài liệu và cả hai bản hợp đồng khi thay đổi tác động đến integration.
4. Điền [mẫu pull request](../../.github/pull_request_template.md) với phạm vi, bằng chứng, tương thích và rollback. Ghi quyết định phê duyệt trong PR hoặc [hồ sơ phê duyệt](../approvals/README.md).
