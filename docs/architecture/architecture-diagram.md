# Sơ đồ kiến trúc và nghiệp vụ

> Source: SRS v0.1 (Planned) — §3.4, §5.1, §6 và Phụ lục A.1–A.11

Các khối Mermaid giữ nội dung của Phụ lục A. [ADR-04](adr/ADR-04.md) ghi công nghệ thực tế của Backend.

## A.1 Kiến trúc mức container

Cạnh liền biểu diễn gọi đồng bộ hoặc truy cập kho dữ liệu của chủ sở hữu. Cạnh chấm biểu diễn sự kiện hoặc telemetry. Các dịch vụ đăng ký sự kiện theo hợp đồng, vì vậy bus trong sơ đồ thể hiện kết nối hạ tầng dùng chung. Khối Mermaid được kiểm tra cú pháp cùng bộ sơ đồ tại Phần 6. Mermaid Flowchart Syntax

```mermaid
flowchart LR
    subgraph client ["Kênh sử dụng"]
        portal["Cổng nghiệp vụ và đối tác"]
        scanner["Trình duyệt quét mã QR"]
        device["Bộ mô phỏng cảm biến"]
    end
    subgraph gateway ["Tầng truy cập"]
        edge["API Gateway và WAF"]
        idp["Keycloak và kho định danh riêng"]
    end
    subgraph service ["Tám dịch vụ triển khai độc lập"]
        farm["Farm Compliance"]
        lot["Lot and Lineage"]
        logistics["Logistics"]
        quality["Quality and Telemetry"]
        trace["Trace Portal"]
        recall["Recall"]
        audit["Audit Evidence"]
        ai["AI Advisory"]
    end
    subgraph datastore ["Kho dữ liệu theo chủ sở hữu"]
        farmDb[("PostgreSQL canh tác")]
        lotDb[("PostgreSQL lô và phả hệ")]
        logDb[("PostgreSQL vận chuyển")]
        qualityDb[("PostgreSQL chất lượng và phân vùng telemetry")]
        traceDb[("PostgreSQL bản chiếu truy xuất")]
        recallDb[("PostgreSQL hồ sơ thu hồi")]
        auditDb[("PostgreSQL sổ bằng chứng")]
        aiDb[("PostgreSQL kết quả AI và kho mô hình")]
        worm[("S3 Object Lock cho bằng chứng")]
        kms["KMS ký checkpoint"]
    end
    subgraph async ["Giao tiếp sự kiện"]
        broker["RabbitMQ quorum queues và DLQ"]
    end
    subgraph observability ["Tầng giám sát"]
        otel["OpenTelemetry Collector"]
        obs["Prometheus, Grafana, Loki và Tempo"]
    end

    portal -->|"HTTPS và OIDC"| edge
    scanner -->|"HTTPS công khai"| edge
    device -->|"HTTPS và định danh thiết bị"| edge
    edge -->|"JWKS"| idp
    edge --> farm & lot & logistics & quality & trace & recall & audit

    farm --> farmDb
    lot --> lotDb
    logistics --> logDb
    quality --> qualityDb
    trace --> traceDb
    recall --> recallDb
    audit --> auditDb & worm & kms
    ai --> aiDb

    logistics -->|"Đặt giữ và xác nhận giao nhận"| lot
    quality -->|"Khóa chất lượng và quyết định xử lý"| lot
    recall -->|"Mở chốt và đối soát phả hệ"| lot
    trace -->|"Đọc trạng thái an toàn hiện hành"| lot
    trace -->|"Hỏi đáp có căn cứ"| ai

    farm & lot & logistics & quality & trace & recall & audit & ai -.->|"Phát sự kiện"| broker
    broker -.->|"Phân phối theo hợp đồng"| farm & lot & logistics & quality & trace & recall & audit & ai
    edge & farm & lot & logistics & quality & trace & recall & audit & ai -.->|"OTLP"| otel
    otel --> obs
```

## A.2 Use Case tổng quát

Cạnh liền nối tác nhân với chức năng họ tham gia. Cạnh chấm thể hiện sự phụ thuộc hoặc chuyển tiếp giữa các luồng.

```mermaid
flowchart LR
    farm["Nhà vườn hoặc hợp tác xã"]
    qa["Cán bộ QA"]
    proc["Nhân viên sơ chế và kho"]
    ship["Điều phối và tài xế"]
    sim["Bộ mô phỏng cảm biến"]
    buyer["Người tiêu dùng"]
    partner["Điểm phân phối hoặc đối tác"]
    rc["Chỉ huy thu hồi"]
    aud["Kiểm toán viên"]
    subgraph system ["Hệ thống truy xuất nguồn gốc"]
        uc1(["UC-01 Ghi nhật ký và duyệt thu hoạch"])
        uc2(["UC-02 Biến đổi lô và phát hành QR"])
        uc3(["UC-03 Giám sát chuyến và xử lý vi phạm"])
        uc4(["UC-04 Neo và xác minh bằng chứng"])
        uc5(["UC-05 Truy ngược bằng QR và hỏi đáp AI"])
        uc6(["UC-06 Kích hoạt và khoanh vùng thu hồi"])
        uc7(["UC-07 Xác nhận xử lý và đóng thu hồi"])
    end
    farm --- uc1
    qa --- uc1 & uc2 & uc3 & uc6 & uc7
    proc --- uc2 & uc7
    ship --- uc3
    sim --- uc3
    aud --- uc4
    buyer --- uc5
    partner --- uc3 & uc5 & uc7
    rc --- uc6 & uc7
    uc1 -.->|"Ghi bằng chứng phê duyệt"| uc4
    uc2 -.->|"Cần bằng chứng trước khi phát hành"| uc4
    uc6 -.->|"Ghi bằng chứng kích hoạt"| uc4
    uc6 -.->|"Phát sinh đầu việc"| uc7
```

## A.3 Duyệt thu hoạch khi AI gián đoạn

Farm giữ quyết định QA và outbox trong một giao dịch. Lô gốc được tạo bất đồng bộ theo từng dòng đã duyệt. Kết quả AI đến sau có thể được lưu để đánh giá chất lượng mô hình. Quyết định QA đã commit giữ nguyên phiên bản và bằng chứng đã sử dụng.

```mermaid
sequenceDiagram
    actor FarmUser as "Nhà vườn"
    actor QaUser as "Cán bộ QA"
    participant Farm as Farm Compliance
    participant Bus as RabbitMQ
    participant AI as AI Advisory
    participant Lot as Lot and Lineage
    participant Audit as Audit Evidence

    FarmUser->>Farm: "Nộp hồ sơ thu hoạch và chứng từ"
    Farm->>Farm: "Lưu phiên bản và tác vụ AI vào outbox"
    Farm-->>FarmUser: "Trả mã hồ sơ và phiên bản đã nộp"
    Farm->>Bus: "Chuyển tác vụ trích xuất"
    Bus->>AI: "Giao tác vụ có mã nguồn"
    QaUser->>Farm: "Mở đúng phiên bản hồ sơ"
    alt "Có gợi ý phù hợp với phiên bản"
        AI->>Bus: "Phát kết quả có vị trí nguồn"
        Bus->>Farm: "Cập nhật gợi ý của phiên bản"
        Farm-->>QaUser: "Hiện gợi ý và trích đoạn để kiểm tra"
    else "AI hết hạn, lỗi hoặc trả ngoài phiên bản"
        Farm-->>QaUser: "Hiện chứng từ gốc và checklist thủ công"
    end
    QaUser->>Farm: "Gửi quyết định trên phiên bản đang xem"
    alt "Hồ sơ đạt và người duyệt đủ quyền"
        Farm->>Farm: "Commit phê duyệt và outbox"
        Farm->>Bus: HarvestApproved
        Bus->>Lot: "Tạo lô theo từng dòng thu hoạch"
        Lot->>Lot: "Commit lô gốc, tồn ban đầu và outbox"
        Bus->>Audit: "Giao sự kiện phê duyệt để ghi bằng chứng"
        Lot->>Bus: "Phát sự kiện tạo lô gốc"
        Bus->>Audit: "Giao sự kiện tạo lô gốc"
    else "Cần bổ sung hoặc từ chối"
        Farm->>Farm: "Ghi quyết định và lý do"
        Farm-->>FarmUser: "Hiện kết quả xem xét"
    end
```

## A.4 Biến đổi lô, neo bằng chứng và cấp QR

Giao dịch Lot kết thúc khi tồn, phả hệ và outbox đã commit. Mỗi lần neo xác nhận đúng ID sự kiện nguồn. Nếu đã có quyết định cấp QR nhưng bước neo quyết định đó gặp lỗi, Trace giữ binding ở trạng thái chờ và tiếp tục xử lý theo cùng ID sau khi phục hồi.

```mermaid
sequenceDiagram
    actor Proc as "Nhân viên sơ chế"
    actor QA as "Cán bộ QA"
    participant Lot as Lot and Lineage
    participant Bus as RabbitMQ
    participant Audit as Audit Evidence
    participant Vault as S3 Object Lock
    participant Trace as Trace Portal

    Proc->>Lot: "Gửi phép biến đổi, lượng cân và khóa lệnh"
    Lot->>Lot: "Khóa chốt mạng và số dư, kiểm tra bảo toàn lượng"
    alt "Đủ điều kiện commit"
        Lot->>Lot: "Commit đầu vào, đầu ra, phả hệ và outbox"
        Lot-->>Proc: "Trả lô mới ở trạng thái chờ bằng chứng"
        Lot->>Bus: TransformationCommitted
        Bus->>Audit: "Giao bản ghi để lập checkpoint"
        Audit->>Audit: "Ghi một lần, lập chuỗi hash và ký checkpoint"
        Audit->>Vault: "Lưu manifest và đoạn bằng chứng đã khóa"
        alt "Đọc lại và xác minh thành công"
            Vault-->>Audit: "Trả phiên bản object được lưu giữ"
            Audit->>Bus: EvidenceAnchored
            Bus->>Lot: "Xác nhận đã neo cho sự kiện nguồn"
            Bus->>Trace: "Cập nhật dữ kiện được phép xét công bố"
            QA->>Trace: "Duyệt binding và phiên bản công bố"
            Trace->>Lot: "Kiểm tra điều kiện hiện hành"
            Lot-->>Trace: "Trả phiên bản và các khóa đang áp dụng"
            opt "Đủ điều kiện lập quyết định phát hành"
                Trace->>Bus: "Phát quyết định phát hành đang chờ neo"
                Bus->>Audit: "Giao bằng chứng phát hành QR"
                Audit->>Vault: "Lưu và xác minh checkpoint phát hành"
                Audit->>Bus: EvidenceAnchored
                Bus->>Trace: "Cho xét kích hoạt binding"
                Trace->>Lot: "Xác nhận lại điều kiện trước khi kích hoạt"
                Lot-->>Trace: "Trả trạng thái an toàn hiện hành"
                alt "Điều kiện phát hành còn hiệu lực"
                    Trace-->>Proc: "Trả tem sau khi kích hoạt"
                else "Có khóa mới hoặc chưa xác minh được"
                    Trace-->>Proc: "Giữ trạng thái chờ xử lý"
                end
            end
        else "KMS hoặc kho bằng chứng không sẵn sàng"
            Audit->>Audit: "Giữ checkpoint chờ và lập cảnh báo"
            Lot-->>Proc: "Tiếp tục báo chờ bằng chứng"
        end
    else "Sai lượng, xung đột hoặc có khóa"
        Lot-->>Proc: "Từ chối và trả lý do theo dòng"
    end
```

## A.5 Nhận telemetry và khóa chất lượng

Một batch nhận thành công xác nhận việc lưu mẫu. Mốc xác lập vi phạm là lúc Quality có đủ dữ kiện theo hồ sơ áp dụng. Mốc khóa có hiệu lực là lúc Lot commit lệnh khóa. QA có thể đối chiếu cả ba mốc khi điều tra hàng đã đi tiếp.

```mermaid
sequenceDiagram
    participant Log as Logistics
    participant Bus as RabbitMQ
    participant Quality as Quality and Telemetry
    participant Simulator as "Bộ mô phỏng cảm biến"
    participant Lot as Lot and Lineage
    actor QA as "Cán bộ QA"

    Log->>Bus: "Phát manifest có phiên bản"
    Bus->>Quality: "Cập nhật lô, khoang và khoảng hiệu lực"
    Simulator->>Quality: "Gửi batch có thời điểm đo và ID mẫu"
    Quality->>Quality: "Lưu hoặc khử trùng từng mẫu"
    Quality-->>Simulator: "Trả kết quả theo từng phần tử"
    Quality->>Quality: "Tính lại cửa sổ theo thời điểm đo"
    alt "Có đủ mẫu để xác lập vi phạm nghiêm trọng"
        Quality->>Quality: "Ghi sự cố và lệnh khóa chờ áp dụng"
        Quality->>Lot: "Áp dụng khóa theo sự cố và lô"
        alt "Có xác nhận commit khóa"
            Lot-->>Quality: "Trả phiên bản khóa và tham chiếu giữ hàng"
            Quality-->>QA: "Báo vi phạm và lượng đã đi tiếp"
        else "Timeout hoặc chưa biết kết quả"
            Quality->>Lot: "Tra kết quả theo khóa lệnh"
            Quality-->>QA: "Báo chưa xác nhận khóa"
        end
    else "Khoảng trống dữ liệu hoặc chưa đủ thời lượng"
        Quality-->>QA: "Nêu dữ kiện thiếu và trạng thái đang theo dõi"
    end
    Log->>Lot: "Xác nhận đã nhận hàng vào khu chờ"
    QA->>Quality: "Gửi kết luận kiểm tra và bằng chứng"
```

## A.6 Kích hoạt và khoanh vùng thu hồi

Lot xác nhận khóa theo lô trước khi kết thúc chốt tạm của vụ việc. Trace đọc trạng thái nguồn ở thời điểm quét. Việc gửi, nhận và xử lý thông báo có thể tiếp tục sau khi khóa đã có hiệu lực.

```mermaid
sequenceDiagram
    actor RC as "Chỉ huy thu hồi"
    participant Recall as Recall
    participant Lot as Lot and Lineage
    participant Bus as RabbitMQ
    participant Trace as Trace Portal
    actor Partner as "Điểm nhận"

    RC->>Recall: "Phê duyệt lệnh thu hồi"
    Recall->>Recall: "Lưu lệnh ở PENDING_ACTIVATION"
    Recall->>Lot: "Mở chốt mạng theo mã lệnh và vụ việc"
    Lot->>Lot: "Commit chốt và ghi mốc phạm vi ban đầu"
    alt "Nhận được xác nhận mở chốt"
        Lot-->>Recall: "Trả mã chốt và mốc commit"
    else "Timeout hoặc mất phản hồi"
        Recall->>Lot: "Tra trạng thái theo khóa lệnh"
        Recall-->>RC: "Báo chưa xác nhận nếu vẫn thiếu kết quả"
    end
    opt "Đã xác nhận được chốt"
        Recall->>Lot: "Yêu cầu khoanh phạm vi theo phả hệ và điểm nhận"
        Lot->>Lot: "Ghi khóa theo lô và xác nhận đủ phạm vi"
        Lot->>Lot: "Kết thúc chốt tạm của riêng vụ việc"
        Lot->>Bus: RecallScopeApplied
        Bus->>Recall: "Giao phiên bản phạm vi đã áp dụng"
        Bus->>Trace: "Cập nhật bản chiếu thu hồi"
        Recall->>Partner: "Gửi việc cách ly theo điểm nhận"
        Partner-->>Recall: "Xác nhận và nộp số liệu xử lý"
    end
    Trace->>Lot: "Đọc trạng thái an toàn khi có lượt quét"
    Lot-->>Trace: "Trả chốt và khóa hiện hành"
```

## A.7 Vòng đời tồn của lô

Một lô được quản lý theo hai chiều. Vòng đời tồn cho biết lượng vật lý còn được quản lý. Trạng thái an toàn hiệu lực quyết định một thao tác cụ thể có được phép thực hiện. Hai chiều này cần thiết vì cùng một lô có thể còn hàng tại kho, có lượng đang vận chuyển và đã bán một phần. Lô đã đóng tồn vẫn có thể thuộc một vụ thu hồi.

Vòng đời tồn. Khi tạo lô, bản ghi và tồn ban đầu được commit cùng giao dịch. REGISTERED biểu diễn bước tạo logic trong giao dịch đó. CLOSED áp dụng sau khi lượng còn lại đã được đối soát hết. Lý do đóng có thể là biến đổi hết, bán hoặc tiêu thụ hết theo hồ sơ, hủy hết, hoặc kết hợp các hình thức xử lý.

```mermaid
stateDiagram-v2
    direction LR
    state "REGISTERED - Đã ghi nhận lô" as Registered
    state "ACTIVE - Đang quản lý lượng vật lý" as Active
    state "CLOSED - Đã đối soát hết lượng vật lý" as Closed

    [*] --> Registered: "Tạo lô gốc hoặc lô đầu ra"
    Registered --> Active: "Xác nhận tồn ban đầu"
    Active --> Active: "Sơ chế một phần, xuất, nhận hoặc cách ly"
    Active --> Active: "Bán, tiêu thụ hoặc hủy một phần"
    Active --> Closed: "Đã bán, tiêu thụ, biến đổi hoặc hủy hết và đối soát xong"
    Closed --> Active: "Nhận trả hợp lệ vào khu cách ly"
```

## A.8 Trạng thái an toàn của lô

Trạng thái an toàn hiệu lực. Lot tính kết quả theo thứ tự ưu tiên: khóa thu hồi theo lô, chốt mạng còn hiệu lực, cách ly hoặc sai lệch, điều kiện chất lượng hoặc bằng chứng đang chờ, rồi mới đến đủ điều kiện. Số dư và phạm vi điểm giữ hàng được kiểm tra cho từng thao tác. Mỗi khóa có nguồn riêng để việc gỡ một khóa vẫn giữ đúng hiệu lực của các khóa khác.

| Tình huống | Kết quả hệ thống |
| --- | --- |
| ACTIVE và bằng chứng biến đổi đang chờ neo | Có thể tra cứu nội bộ lô và số dư. Từ chối thao tác phát hành cần bằng chứng đã neo. |
| ACTIVE và có khóa thu hồi | Cho kiểm đếm, ghi nhận cách ly, hoàn trả hoặc hủy theo quyền. Chặn cấp phát để bán hoặc đưa vào phép biến đổi thông thường. |
| CLOSED và xác định thuộc phạm vi thu hồi | Giữ trạng thái đóng tồn, tạo tác động thu hồi và liệt kê lượng đã bán hoặc đã xử lý cho đối soát. |
| CLOSED và có hoàn trả hợp lệ | Mở lại lượng vật lý thực trả, tham chiếu giao dịch bán gốc, nhập cách ly và áp dụng các khóa đang có. |
| Kết thúc chốt tạm của một vụ trong khi còn vụ khác | Tính lại kết quả trên tất cả chốt và khóa còn hiệu lực trước khi quyết định cho phép thao tác. |

```mermaid
stateDiagram-v2
    direction LR
    state "Chờ chất lượng hoặc bằng chứng" as Pending
    state "Đủ điều kiện cho thao tác được xét" as Eligible
    state "Cách ly hoặc chờ xác minh" as Hold
    state "Chốt mạng đang khoanh phạm vi" as Barrier
    state "Đã áp dụng khóa thu hồi theo lô" as Recalled
    state Review <<choice>>

    [*] --> Pending: "Khởi tạo lô"
    Pending --> Eligible: "Đủ điều kiện QA, bằng chứng và số dư"
    Eligible --> Hold: "Vi phạm hoặc nghi sai lệch"
    Pending --> Hold: "Phát hiện vi phạm trước phát hành"
    Hold --> Review: "QA xử lý nguyên nhân cách ly"
    Pending --> Barrier: "Mở chốt mạng"
    Eligible --> Barrier: "Mở chốt mạng"
    Hold --> Barrier: "Mở chốt mạng"
    Barrier --> Recalled: "Xác nhận lô thuộc phạm vi thu hồi"
    Barrier --> Review: "Đã khoanh đủ và lô ở ngoài phạm vi"
    Recalled --> Recalled: "Đóng vụ việc hoặc còn khóa thu hồi khác"
    Recalled --> Review: "Có quyết định hợp lệ xử lý khóa thu hồi cuối"
    Review --> Recalled: "Còn khóa thu hồi theo lô"
    Review --> Barrier: "Còn chốt mạng đang áp dụng"
    Review --> Hold: "Còn cách ly hoặc sai lệch"
    Review --> Pending: "Còn thiếu điều kiện phát hành"
    Review --> Eligible: "Đủ điều kiện cho thao tác"
```

## A.9 Phả hệ gộp, sơ chế, tách và lan truyền thu hồi

Lô gốc A 60 kg được chia thành A1 40 kg và A2 20 kg. A1 gộp với lô gốc B 40 kg thành M 80 kg. Sơ chế M cho P 76 kg, ghi hao hụt 4 kg. P được tách thành C1 46 kg và C2 30 kg.

QA xác định trong fixture rằng sự cố tiếp xúc chỉ xảy ra với A1 sau khi A1 và A2 đã tách. Đường đỏ là phạm vi truy xuôi từ A1. B là đầu vào liên quan của mẻ gộp. A2 là nhánh độc lập theo bằng chứng của fixture. Nếu bằng chứng thay đổi và chỉ ra sự cố có từ trước bước tách, điểm bắt đầu truy xuôi sẽ chuyển lên A và khi đó bao gồm cả A2.

Kết quả đối soát dự kiến. Trong 76 kg thành phẩm chịu ảnh hưởng, 50 kg tại kho cần cách ly, 10 kg đang đi cần điều phối dừng hoặc chuyển vào khu cách ly, và 16 kg đã bán cần được tính vào phạm vi cảnh báo. Hồ sơ sơ chế giải trình 4 kg hao hụt. Báo cáo cộng lượng ở các điểm cuối của chuỗi bàn giao, do đó các lượng trung gian M và P chỉ được dùng để giải thích phả hệ.

```mermaid
flowchart LR
    a["Lô gốc A · 60 kg"]
    b["Lô gốc B · 40 kg"]
    pre{"Tách trước sự cố"}
    a1["A1 · 40 kg · Lô nghi vấn"]
    a2["A2 · 20 kg · Nhánh độc lập"]
    merge{"Gộp nguyên liệu"}
    mix["M · 80 kg"]
    process{"Sơ chế"}
    clean["P · 76 kg"]
    waste["Hao hụt · 4 kg · Có chứng từ"]
    split{"Tách đóng gói"}
    c1["C1 · 46 kg"]
    c2["C2 · 30 kg"]
    dc["Trung tâm phân phối · 30 kg tại kho"]
    storeX["Cửa hàng X · 16 kg đã bán"]
    storeY["Cửa hàng Y · 20 kg tại kho"]
    truck["Chuyến tới cửa hàng Z · 10 kg đang đi"]

    a --> pre
    pre --> a1
    pre --> a2
    a1 --> merge
    b --> merge
    merge --> mix
    mix --> process
    process --> clean
    process -.-> waste
    clean --> split
    split --> c1
    split --> c2
    c1 --> dc
    c1 --> storeX
    c2 --> storeY
    c2 --> truck

    classDef affected fill:#fee2e2,stroke:#b91c1c,color:#7f1d1d
    classDef separate fill:#ecfdf5,stroke:#047857,color:#064e3b
    class a1,merge,mix,process,clean,split,c1,c2,dc,storeX,storeY,truck affected
    class a2 separate
    linkStyle 3,5,6,7,9,10,11,12,13,14,15 stroke:#b91c1c,stroke-width:3px
```

## A.10 ERD của Lot, Recall và Audit

Các sơ đồ thể hiện quan hệ logic của tám miền dữ liệu. PK, FK và UK được thực thi trong database của chủ sở hữu. Tham chiếu đến dịch vụ khác được truyền qua ID và phiên bản hợp đồng. Ví dụ, RECALL_ITEM.affectedLotRef chứa ID do Lot cấp, còn quan hệ giữa RECALL_ITEM và RECALL_RECIPIENT nằm hoàn toàn trong Recall DB.

Lot DB sở hữu các bảng từ LOT đến RECALL_BARRIER. Phả hệ lưu cạnh hai phía của TRANSFORMATION. Tra ngược từ lô đầu ra qua TRANSFORM_OUTPUT rồi tìm các đầu vào. Truy xuôi từ TRANSFORM_INPUT qua phép biến đổi đến các đầu ra. NETWORK_GATE cung cấp điểm khóa giao dịch. RECALL_BARRIER lưu chốt đang chạy theo từng vụ.

Recall DB sở hữu RECALL_CASE, RECALL_SCOPE, RECALL_ITEM, RECALL_RECIPIENT và RECALL_ACTION. Mỗi phiên bản phạm vi giữ mốc dữ liệu do Lot xác nhận, lượng dự kiến và bằng chứng đường lan truyền. Các phản hồi đã xác minh được đối chiếu với phần phạm vi thay đổi khi mở phiên bản mới.

Audit DB sở hữu AUDIT_STREAM, AUDIT_ENTRY và CHECKPOINT. Khóa ghép streamId + sequenceNo định vị một bản ghi. Checkpoint trỏ đến đúng phiên bản object đã khóa và phiên bản khóa ký. Checkpoint nhịp giám sát có thể dùng cùng hash cuối khi chưa có sự kiện mới.

Ràng buộc triển khai. Lot áp dụng unique theo cặp harvestApprovalRef + harvestLineRef đối với lô gốc và kiểm tra số dư khả dụng trong giao dịch. Các nhóm lượng đặt giữ và cách ly dùng để tính tồn khả dụng phải loại trừ nhau. Khi khóa ảnh hưởng lượng đang đặt giữ, Lot cập nhật trạng thái đặt giữ và cách ly trong cùng giao dịch. Mốc khoanh vùng là mốc dữ liệu Lot đã xác nhận theo snapshot giao dịch. Recall dùng khóa ngoại ghép từ một hành động xử lý về đúng bộ caseId + scopeVersion + affectedLotRef + recipientRef. Audit lưu canonicalPayload dưới dạng byte chuẩn hóa dùng để kiểm tra hash.

```mermaid
erDiagram
    LOT ||--o{ LOT_BALANCE : "có số dư"
    LOT ||..o{ RESERVATION : "được đặt giữ"
    LOT ||..o{ STOCK_MOVEMENT : "có dịch chuyển"
    LOT ||--o{ TRANSFORM_INPUT : "tham gia đầu vào"
    TRANSFORMATION ||--|{ TRANSFORM_INPUT : "tiêu thụ"
    TRANSFORMATION ||..|{ TRANSFORM_OUTPUT : "tạo đầu ra"
    LOT ||--o| TRANSFORM_OUTPUT : "được tạo từ"
    LOT ||..o{ LOT_SAFETY_LOCK : "chịu khóa"

    RECALL_CASE ||--o{ RECALL_SCOPE : "có phiên bản phạm vi"
    RECALL_SCOPE ||--|{ RECALL_ITEM : "chứa lô ảnh hưởng"
    RECALL_ITEM ||--o{ RECALL_RECIPIENT : "giao việc cho điểm nhận"
    RECALL_RECIPIENT ||..o{ RECALL_ACTION : "ghi nhận xử lý"

    AUDIT_STREAM ||--o{ AUDIT_ENTRY : "nối bản ghi"
    AUDIT_STREAM ||--o{ CHECKPOINT : "chốt theo kỳ"

    LOT {
        uuid lotId PK
        uuid networkId
        uuid harvestApprovalRef
        uuid harvestLineRef
        string productCode
        bigint createdQuantityG
        string lifecycleState
        bigint version
    }
    LOT_BALANCE {
        uuid lotId PK, FK
        string positionKey PK
        string positionType
        bigint physicalG
        bigint reservedG
        bigint quarantinedG
    }
    RESERVATION {
        uuid reservationId PK
        uuid lotId FK
        string positionKey
        uuid shipmentRef
        bigint quantityG
        timestamp expiresAt
        string status
    }
    STOCK_MOVEMENT {
        uuid movementId PK
        uuid lotId FK
        string fromPositionKey
        string toPositionKey
        uuid shipmentRef
        string movementType
        bigint quantityG
        timestamp occurredAt
        bigint commitPosition
    }
    TRANSFORMATION {
        uuid transformationId PK
        uuid networkId
        string transformationType
        bigint measuredLossG
        bigint signedScaleDeltaG
        string lossReason
        string policyVersionRef
        timestamp occurredAt
        bigint commitPosition
    }
    TRANSFORM_INPUT {
        uuid transformationId PK, FK
        uuid lotId PK, FK
        bigint quantityG
    }
    TRANSFORM_OUTPUT {
        uuid lotId PK, FK
        uuid transformationId FK
        bigint quantityG
    }
    LOT_SAFETY_LOCK {
        uuid lockId PK
        uuid lotId FK
        string sourceType
        uuid sourceRef
        string lockScope
        string status
        timestamp appliedAt
        timestamp liftedAt
    }
    NETWORK_GATE {
        uuid networkId PK
        bigint gateVersion
    }
    RECALL_BARRIER {
        uuid caseRef PK
        uuid networkId FK
        bigint activationPosition
        string status
    }
    NETWORK_GATE ||..o{ RECALL_BARRIER : "quản lý chốt từng vụ"

    RECALL_CASE {
        uuid caseId PK
        uuid networkId
        uuid seedLotRef
        uuid activationCommandId UK
        string status
    }
    RECALL_SCOPE {
        uuid caseId PK, FK
        bigint scopeVersion PK
        bigint lotCommitWatermark
    }
    RECALL_ITEM {
        uuid caseId PK, FK
        bigint scopeVersion PK, FK
        uuid affectedLotRef PK
        string lineageProofRef
    }
    RECALL_RECIPIENT {
        uuid caseId PK, FK
        bigint scopeVersion PK, FK
        uuid affectedLotRef PK, FK
        uuid recipientRef PK
        bigint expectedQuantityG
        string acknowledgementState
    }
    RECALL_ACTION {
        uuid actionId PK
        uuid caseId FK
        bigint scopeVersion FK
        uuid affectedLotRef FK
        uuid recipientRef FK
        string disposition
        bigint quantityG
        string evidenceRef
    }
    AUDIT_STREAM {
        uuid streamId PK
        uuid networkId UK
        bigint lastSequence
        string lastHash
    }
    AUDIT_ENTRY {
        uuid streamId PK, FK
        bigint sequenceNo PK
        uuid sourceEventId UK
        string previousHash
        string entryHash
        bytes canonicalPayload
        uuid correctionOfEventRef
        timestamp recordedAt
    }
    CHECKPOINT {
        uuid streamId PK, FK
        bigint checkpointNo PK
        bigint fromSequence
        bigint toSequence
        string headHash
        string previousCheckpointHash
        string signingKeyVersion
        bytes signature
        string objectKey
        string objectVersionId
        string status
    }
```

## A.11 ERD của Farm, Logistics, Quality, Trace và AI

Farm DB giữ vùng trồng, mùa vụ, nhật ký và phiên bản hồ sơ thu hoạch. Khóa ghép của HARVEST_LINE là nguồn để Lot khử trùng tạo lô gốc.

Logistics DB giữ phiên bản manifest đã phát hành và hồ sơ bàn giao. custodyCommandRef phục vụ đối soát kết quả chuyển tồn ở Lot.

Quality DB giữ mẫu đo của từng thiết bị một lần. ASSIGNMENT_LOT liên kết lô với khoảng phơi nhiễm và hồ sơ chất lượng, vì nhiều lô trong cùng khoang có thể có ngưỡng khác nhau. SENSOR_READING.assignmentId có thể để trống trong lúc chờ đối chiếu manifest.

Trace DB giữ bản chiếu, bản công bố và lịch sử binding. Ràng buộc unique có điều kiện đảm bảo mỗi lô chỉ có một binding đang hoạt động.

AI DB giữ phiên bản mô hình, nguồn của tác vụ và kết quả có trích dẫn. Quyết định QA được lưu tại miền có quyền phê duyệt tương ứng.

Chi tiết khi chuyển sang schema vật lý. Mỗi DB nghiệp vụ triển khai outbox và inbox cục bộ theo hợp đồng sự kiện. Với bảng telemetry phân vùng theo thời gian, khóa nhận diện deviceRef + readingId cần được bảo đảm trên toàn cửa sổ hỗ trợ gửi lại. Có thể thực thi khóa này bằng bảng khử trùng riêng trong Quality DB và commit cùng lần lưu mẫu. Các quyết định chất lượng và phiên bản sự cố lưu tham chiếu bằng chứng để tái lập trạng thái đã dùng tại thời điểm phát hành.

```mermaid
erDiagram
    FARM_PLOT ||..o{ FARM_CYCLE : "có mùa vụ"
    FARM_CYCLE ||..o{ FARM_ACTIVITY : "có tác nghiệp"
    FARM_CYCLE ||..o{ HARVEST_APPROVAL : "có hồ sơ thu hoạch"
    HARVEST_APPROVAL ||--|{ HARVEST_LINE : "duyệt sản lượng"

    SHIPMENT ||--o{ MANIFEST_VERSION : "có phiên bản"
    MANIFEST_VERSION ||--|{ MANIFEST_LINE : "liệt kê hàng"
    SHIPMENT ||..o{ HANDOVER : "có lần bàn giao"

    QUALITY_PROFILE ||..o{ ASSIGNMENT_LOT : "áp dụng theo mặt hàng"
    DEVICE_ASSIGNMENT ||..o{ ASSIGNMENT_LOT : "xác định lô trong khoang"
    DEVICE_ASSIGNMENT |o..o{ SENSOR_READING : "gắn mẫu hợp lệ"
    ASSIGNMENT_LOT ||..o{ QUALITY_EXCURSION : "phát hiện sự cố"

    TRACE_VIEW ||--o{ PUBLICATION : "có nội dung công bố"
    TRACE_VIEW ||..o{ QR_BINDING : "cấp mã theo lô"
    AI_MODEL ||..o{ AI_RUN : "thực hiện suy luận"

    FARM_PLOT {
        uuid plotId PK
        uuid organizationId
        string plotCode
    }
    FARM_CYCLE {
        uuid cropCycleId PK
        uuid plotId FK
        string productCode
    }
    FARM_ACTIVITY {
        uuid activityId PK
        uuid cropCycleId FK
        timestamp occurredAt
        string activityKind
        string evidenceRef
    }
    HARVEST_APPROVAL {
        uuid approvalId PK
        uuid cropCycleId FK
        uuid dossierId
        bigint dossierVersion
        string decision
        uuid reviewerRef
    }
    HARVEST_LINE {
        uuid approvalId PK, FK
        uuid harvestLineId PK
        bigint netQuantityG
        timestamp harvestedAt
    }
    SHIPMENT {
        uuid shipmentId PK
        uuid networkId
        string status
    }
    MANIFEST_VERSION {
        uuid shipmentId PK, FK
        bigint manifestVersion PK
        timestamp effectiveAt
    }
    MANIFEST_LINE {
        uuid shipmentId PK, FK
        bigint manifestVersion PK, FK
        uuid lineId PK
        uuid lotRef
        string compartmentKey
        bigint plannedQuantityG
    }
    HANDOVER {
        uuid handoverId PK
        uuid shipmentId FK
        uuid lotRef
        uuid custodyCommandRef
        string evidenceRef
        bigint actualQuantityG
    }
    QUALITY_PROFILE {
        uuid profileVersionId PK
        string productCode
        jsonb thresholds
        timestamp effectiveAt
    }
    DEVICE_ASSIGNMENT {
        uuid assignmentId PK
        uuid deviceRef
        uuid shipmentRef
        bigint manifestVersionRef
        string compartmentKey
        timestamp validFrom
        timestamp validUntil
    }
    ASSIGNMENT_LOT {
        uuid assignmentLotId PK
        uuid assignmentId FK
        uuid lotRef
        uuid profileVersionId FK
        timestamp exposureFrom
        timestamp exposureUntil
    }
    SENSOR_READING {
        uuid deviceRef PK
        uuid readingId PK
        uuid assignmentId FK
        timestamp measuredAt
        timestamp receivedAt
        decimal temperatureC
        decimal humidityPct
    }
    QUALITY_EXCURSION {
        uuid excursionId PK
        uuid assignmentLotId FK
        bigint revision
        timestamp startsAt
        timestamp endsAt
        string severity
        string lotLockStatus
    }
    TRACE_VIEW {
        uuid lotRef PK
        bigint lotVersion
        jsonb lineageProjection
    }
    PUBLICATION {
        uuid lotRef PK, FK
        bigint publicationVersion PK
        jsonb approvedFields
        uuid evidenceEventRef
    }
    QR_BINDING {
        uuid bindingId PK
        uuid lotRef FK
        string publicKey UK
        string status
    }
    AI_MODEL {
        uuid modelVersionId PK
        string artifactRef
        string approvalStatus
    }
    AI_RUN {
        uuid runId PK
        uuid modelVersionId FK
        string taskKind
        string sourceVersionRef
        jsonb resultAndCitations
        string status
    }
```
