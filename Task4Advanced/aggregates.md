# Агрегаты (границы, инварианты, ключи)

## Clinical Care

### Patient
- **Корень:** `PatientId`
- **Состав:** демография, статусы, ссылка на `SubjectId`
- **Инварианты:** один активный медицинский идентификатор в клинике; нельзя удалить пациента с открытыми Encounter
- **Публичные события:** `PatientRegistered`, `PatientUpdated`, `PatientMerged`

### Encounter
- **Корень:** `EncounterId` (ссылка на `PatientId`)
- **Состав:** тип визита, клиника, врач, статусы, коды оказанных услуг (не финпроводки)
- **Инварианты:** закрытый визит неизменяем без compensating action; у визита ровно один пациент; `EncounterBillableReady` публикуется только для закрытого визита и ровно один раз
- **События:** `EncounterStarted`, `EncounterClosed`, `EncounterBillableReady`

### StudyOrder
- **Корень:** `OrderId`
- **Состав:** тип исследования, статус, ссылка на Encounter/Patient, ссылка на `StudyJobId`
- **Инварианты:** заказ нельзя отправить в AI без валидного Encounter и действующего согласия пациента; результат исследования хранится в Clinical, не в Analytics
- **События:** `StudyRequested`, `StudyCompleted` (клиническое закрытие заказа)

### ClinicStock
- **Корень:** `ClinicId` + `Sku`
- **Состав:** остатки расходников и препаратов, ссылки на поставки
- **Инварианты:** остаток не отрицательный; одна поставка (`ShipmentId`) учитывается один раз
- **События:** `StockReplenished`

### MedicalRecord (внутренний)
- **Корень:** `RecordId` / версия карты
- **Инварианты:** не публикуется целиком во внешние BC; наружу — только ссылки и минимальный контекст по политике
- **События наружу:** нет «дампа карты»; только точечные факты с ACL

## Fintech Banking

### CustomerProfile (банковский)
- **Корень:** `CustomerId` (+ опциональная связь `SubjectId` / `PatientId` через линковку)
- **Инварианты:** KYC-статус обязателен для кредитных продуктов; один `SubjectId` связан не более чем с одним `CustomerId`
- **События:** `CustomerLinkedToSubject`, `KycStatusChanged`

### Account
- **Корень:** `AccountId`
- **Инварианты:** баланс согласован с проводками; закрытый счёт не принимает платежи
- **События:** `AccountOpened`, `AccountClosed`

### Invoice
- **Корень:** `InvoiceId` (уникальная ссылка на `EncounterId`)
- **Состав:** плательщик (`CustomerId`), позиции по кодам услуг, сумма, статус
- **Инварианты:** не более одного инвойса на визит (идемпотентность по `encounter_id`); сумма = сумма позиций; оплаченный инвойс неизменяем
- **События:** `InvoiceIssued`

### LoanContract
- **Корень:** `LoanId`
- **Состав:** условия, график, статус
- **Инварианты:** сумма/ставка/срок валидны на момент создания; выдача только при KYC ok; досрочное погашение через отдельные команды
- **События:** `LoanContractCreated`, `LoanDisbursed`, `LoanClosed`

### Payment
- **Корень:** `PaymentId`
- **Инварианты:** идемпотентность по `IdempotencyKey`; сумма > 0
- **События:** `PaymentPosted`, `PaymentFailed`

## AI Diagnostics

### StudyJob
- **Корень:** `StudyJobId` (связь с `OrderId`)
- **Состав:** модель, входные артефакты (ссылки), статус
- **Инварианты:** инференс только при валидной ссылке на заказ и approved-модели; один активный job на `OrderId`; артефакты с шифрованием
- **События:** `StudyAiStarted`, `StudyAiCompleted`, `StudyAiFailed`

### ModelRelease
- **Корень:** `ModelVersionId`
- **Инварианты:** в prod только approved версии
- **События:** `ModelApproved`, `ModelRetired`

## Partner Ecosystem

### PartnerContract
- **Корень:** `ContractId`
- **Инварианты:** активный контракт обязателен для поставок
- **События:** `PartnerContractActivated`, `PartnerContractSuspended`

### Shipment
- **Корень:** `ShipmentId`
- **Инварианты:** поставка только по активному контракту; принятая или отклонённая поставка не меняет статус повторно
- **События:** `SupplyDelivered`, `SupplyRejected`

### Device
- **Корень:** `DeviceId`
- **Инварианты:** устройство привязано к клинике/контракту
- **События:** `DeviceRegistered`, `DeviceTelemetryReceived` (высокочастотная телеметрия агрегируется по окну до публикации)

## Identity & Access

### Subject
- **Корень:** `SubjectId`
- **Состав:** тип (физлицо / сотрудник / партнёр), внешние идентификаторы, статус
- **Инварианты:** `SubjectId` неизменяем и не переиспользуется; слияние дублей только через `SubjectMerged`
- **События:** `SubjectCreated`, `SubjectMerged`

### Consent
- **Корень:** `ConsentId` (`SubjectId` + цель обработки)
- **Состав:** цель (лечение, ИИ-анализ, банковский скоринг), срок, статус
- **Инварианты:** одно действующее согласие на пару субъект + цель; отозванное согласие не восстанавливается, только новое
- **События:** `ConsentGranted`, `ConsentRevoked`

## Analytics & Data Products

### DataProduct
- **Корень:** `DataProductId` + версия контракта
- **Инварианты:** в контракте нет PHI-полей медкарт/исследований; обязателен owner и SLO качества
- **События:** `DataProductPublished`, `DataProductDeprecated`

### AccessPolicy
- **Корень:** `PolicyId`
- **Инварианты:** deny-by-default для чувствительных атрибутов
- **События:** `AccessPolicyChanged`
