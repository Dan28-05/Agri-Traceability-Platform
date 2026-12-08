# ADR-02 — Bằng chứng chống sửa

> Source: SRS v0.1 (Planned) — §3.2

## Quyết định dự kiến trong SRS

Dùng sổ append-only, chuỗi hash SHA-256, JSON Canonicalization Scheme, checkpoint ký bằng KMS và lưu bản ghi chuẩn hóa cùng checkpoint trên S3 Object Lock ở tài khoản lưu trữ riêng. Verifier giữ quyền đọc và xác minh độc lập.

## Phương án đã xem xét và hệ quả

Audit table trong DB nghiệp vụ thuận tiện, nhưng quản trị viên có quyền sửa sâu có thể viết lại cả dữ liệu lẫn lịch sử trong cùng miền tin cậy. Blockchain đa bên cần cơ chế quản trị nút, khóa và đồng thuận giữa các tổ chức. Pilot có thể đạt mục tiêu kiểm toán với một bên lưu giữ độc lập, bằng chứng ký và thời hạn lưu rõ ràng. RFC 8785 · S3 Object Lock
