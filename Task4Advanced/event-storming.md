# Event Storming — обзор

## Сквозные сценарии

1. **Регистрация пациента → визит → счёт → оплата**
   Регистратор `RegisterPatient` → `Patient` → `PatientRegistered` → Fintech-политика `LinkCustomerToSubject` → `CustomerLinkedToSubject` → read model связки в Clinical.
   Врач `StartEncounter` / `CloseEncounter` → `Encounter` → `EncounterClosed`, `EncounterBillableReady` → Fintech-политика `IssueInvoice` → `Invoice` → `InvoiceIssued` → пациент `PostPayment` → `PaymentPosted`.

2. **Исследование с ИИ**
   Врач `RequestStudy` (с проверкой read model согласий) → `StudyOrder` → `StudyRequested` → AI-политика `StartInference` → `StudyJob` → `StudyAiStarted` и затем `StudyAiCompleted` или `StudyAiFailed` → Clinical-политика `AcceptAiResult` → `StudyOrder` → `StudyCompleted`. Analytics получает только ops-метрики ИИ, не снимки.

3. **Кредит**
   Клиент банка `CreateLoanContract` → `LoanContract` → `LoanContractCreated` → политика (KYC ok) `DisburseLoan` → `LoanDisbursed`. Регистрация пациента кредит не создаёт.

4. **Партнёрский контур**
   `ActivateContract` → `PartnerContractActivated`; ERP партнёра `RegisterDelivery` → `Shipment` → `SupplyDelivered` → Clinical-политика `ReplenishStock` → `ClinicStock` → `StockReplenished`. Оборудование (MQTT) `IngestTelemetry` → `Device` → `DeviceTelemetryReceived` → Partner KPI mart.

5. **Согласия**
   Пациент `GrantConsent` → `Consent` → `ConsentGranted` → read model согласий в Clinical, используется перед `RequestStudy`.

6. **Self-service**
   Доменные события (без PHI медкарт) материализуются в marts → Portal.