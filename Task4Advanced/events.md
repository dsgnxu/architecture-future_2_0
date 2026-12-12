# Каталог доменных событий

## Конверт (published language)

```json
{
  "event_id": "uuid",
  "event_type": "PatientRegistered",
  "event_version": 1,
  "occurred_at": "2026-12-08T09:00:00Z",
  "producer": "clinical-care",
  "correlation_id": "uuid",
  "causation_id": "uuid",
  "subject_id": "uuid-or-null",
  "payload": {}
}
```

Топик: `<domain>.<aggregate>.<event>`, например `clinical.patient.registered`. Ключ партиции — идентификатор агрегата: так все события одного агрегата читаются по порядку.

## Правила доставки и версионирования

- **Публикация:** transactional outbox в БД домена → Kafka. Событие не теряется при падении сервиса между коммитом и отправкой.
- **Гарантия:** at-least-once. Консьюмеры идемпотентны: дедупликация по `event_id`, бизнес-идемпотентность по ключу агрегата (например, один `Invoice` на `encounter_id`).
- **Порядок:** гарантирован только внутри ключа партиции; между агрегатами порядок не предполагается.
- **Схемы:** Avro/JSON Schema в Schema Registry, режим совместимости `BACKWARD`. Добавление опционального поля — та же версия; breaking change — новый `event_version` и параллельная публикация обеих версий на период миграции (риск A3 из Task3).
- **Ошибки:** после N повторов сообщение уходит в DLQ топика `<topic>.dlq` с возможностью replay.
- **PHI:** `patient_id` и `physician_id` для Analytics псевдонимизируются на входе в платформу данных; коды диагнозов в события не попадают.

---

## Identity & Access

| Событие | Семантика | Топик / ключ | Минимальный payload | Подписчики |
| --- | --- | --- | --- | --- |
| **SubjectCreated** | Заведён субъект холдинга | `identity.subject.created` / `subject_id` | `subject_id`, `subject_type` | Clinical, Fintech |
| **SubjectMerged** | Слиты дубли субъекта | `identity.subject.merged` / `subject_id` | `subject_id`, `merged_ids[]` | Clinical, Fintech, Analytics |
| **ConsentGranted** | Субъект дал согласие на цель обработки | `identity.consent.granted` / `subject_id` | `consent_id`, `subject_id`, `purpose`, `valid_until` | Clinical, AI Diagnostics |
| **ConsentRevoked** | Согласие отозвано | `identity.consent.revoked` / `subject_id` | `consent_id`, `subject_id`, `purpose`, `revoked_at` | Clinical, AI Diagnostics, Fintech |

## Clinical Care

| Событие | Семантика | Топик / ключ | Минимальный payload | Подписчики |
| --- | --- | --- | --- | --- |
| **PatientRegistered** | Зарегистрирован новый пациент | `clinical.patient.registered` / `patient_id` | `patient_id`, `subject_id?`, `clinic_id`, `registered_at` | Fintech, Analytics |
| **PatientUpdated** | Изменены демографические поля | `clinical.patient.updated` / `patient_id` | `patient_id`, `changed_fields[]` | Analytics |
| **PatientMerged** | Слиты дубли карточек пациента | `clinical.patient.merged` / `patient_id` | `patient_id`, `merged_ids[]` | Fintech, Analytics |
| **EncounterStarted** | Открыт визит | `clinical.encounter.started` / `encounter_id` | `encounter_id`, `patient_id`, `clinic_id`, `physician_id` | Analytics |
| **EncounterClosed** | Визит закрыт | `clinical.encounter.closed` / `encounter_id` | `encounter_id`, `patient_id`, `closed_at`, `encounter_type` | Analytics |
| **EncounterBillableReady** | Готовы данные для биллинга (без клинических PHI) | `clinical.encounter.billable-ready` / `encounter_id` | `encounter_id`, `patient_id`, `service_codes[]`, `amount_hint?` | Fintech |
| **StudyRequested** | Назначено исследование (в т.ч. для ИИ) | `clinical.study-order.requested` / `order_id` | `order_id`, `encounter_id`, `patient_id`, `modality`, `priority`, `artifact_ref` | AI Diagnostics |
| **StudyCompleted** | Клинически закрыт заказ исследования | `clinical.study-order.completed` / `order_id` | `order_id`, `encounter_id`, `status`, `ai_job_id?` | Analytics |
| **StockReplenished** | Склад клиники пополнен поставкой | `clinical.stock.replenished` / `clinic_id` | `clinic_id`, `sku`, `qty`, `shipment_id` | Analytics |

## Fintech Banking

| Событие | Семантика | Топик / ключ | Минимальный payload | Подписчики |
| --- | --- | --- | --- | --- |
| **CustomerLinkedToSubject** | Банковский клиент связан с субъектом холдинга | `fintech.customer.linked` / `customer_id` | `customer_id`, `subject_id`, `patient_id?` | Clinical, Analytics |
| **KycStatusChanged** | Изменён KYC-статус клиента | `fintech.customer.kyc-changed` / `customer_id` | `customer_id`, `kyc_status` | Analytics |
| **AccountOpened** | Открыт счёт | `fintech.account.opened` / `account_id` | `account_id`, `customer_id`, `currency` | Analytics |
| **AccountClosed** | Закрыт счёт | `fintech.account.closed` / `account_id` | `account_id`, `closed_at` | Analytics |
| **InvoiceIssued** | Выставлен счёт за визит | `fintech.invoice.issued` / `invoice_id` | `invoice_id`, `encounter_id`, `customer_id?`, `amount`, `currency` | Analytics |
| **LoanContractCreated** | Создан кредитный договор | `fintech.loan.created` / `loan_id` | `loan_id`, `customer_id`, `principal`, `currency`, `term_months` | Analytics |
| **LoanDisbursed** | Кредит выдан | `fintech.loan.disbursed` / `loan_id` | `loan_id`, `disbursed_at`, `amount` | Analytics |
| **LoanClosed** | Договор закрыт | `fintech.loan.closed` / `loan_id` | `loan_id`, `closed_at`, `reason` | Analytics |
| **PaymentPosted** | Платёж проведён | `fintech.payment.posted` / `payment_id` | `payment_id`, `account_id`, `invoice_id?`, `amount`, `currency`, `posted_at` | Analytics |
| **PaymentFailed** | Платёж отклонён | `fintech.payment.failed` / `payment_id` | `payment_id`, `reason_code` | Analytics, ops |

## AI Diagnostics

| Событие | Семантика | Топик / ключ | Минимальный payload | Подписчики |
| --- | --- | --- | --- | --- |
| **StudyAiStarted** | Старт инференса | `ai.study-job.started` / `order_id` | `study_job_id`, `order_id`, `model_version` | Analytics |
| **StudyAiCompleted** | Пройдено исследование ИИ (результат готов) | `ai.study-job.completed` / `order_id` | `study_job_id`, `order_id`, `model_version`, `finding_ref` (URI в защищённом store), `confidence` | Clinical, Analytics (без тела finding) |
| **StudyAiFailed** | Инференс не удался | `ai.study-job.failed` / `order_id` | `study_job_id`, `order_id`, `error_code` | Clinical, Analytics |
| **ModelApproved** | Модель допущена в prod | `ai.model.approved` / `model_version` | `model_version`, `approved_at` | AI ops, Analytics |
| **ModelRetired** | Модель выведена из prod | `ai.model.retired` / `model_version` | `model_version`, `retired_at`, `replacement?` | AI ops, Analytics |

## Partner Ecosystem

| Событие | Семантика | Топик / ключ | Минимальный payload | Подписчики |
| --- | --- | --- | --- | --- |
| **PartnerContractActivated** | Контракт с партнёром активен | `partner.contract.activated` / `contract_id` | `contract_id`, `partner_id`, `partner_type` (`pharma`/`device`) | Analytics |
| **PartnerContractSuspended** | Контракт приостановлен | `partner.contract.suspended` / `contract_id` | `contract_id`, `reason` | Clinical, Analytics |
| **SupplyDelivered** | Поставка получена | `partner.shipment.delivered` / `shipment_id` | `shipment_id`, `contract_id`, `clinic_id`, `sku`, `qty` | Clinical, Analytics |
| **SupplyRejected** | Поставка отклонена | `partner.shipment.rejected` / `shipment_id` | `shipment_id`, `reason_code` | Analytics |
| **DeviceRegistered** | Устройство зарегистрировано в клинике | `partner.device.registered` / `device_id` | `device_id`, `clinic_id`, `contract_id` | Clinical, Analytics |
| **DeviceTelemetryReceived** | Агрегат телеметрии за окно | `partner.device.telemetry` / `device_id` | `device_id`, `window_start`, `metrics{}` | Analytics |

## Analytics & Data Products

| Событие | Семантика | Топик / ключ | Минимальный payload | Подписчики |
| --- | --- | --- | --- | --- |
| **DataProductPublished** | Опубликована версия витрины/продукта | `analytics.data-product.published` / `data_product_id` | `data_product_id`, `version`, `owner`, `schema_ref` | Portal, домены-потребители |
| **DataProductDeprecated** | Версия продукта выводится из обращения | `analytics.data-product.deprecated` / `data_product_id` | `data_product_id`, `version`, `sunset_at` | Portal, домены-потребители |
| **AccessPolicyChanged** | Изменена политика доступа к витрине | `analytics.access-policy.changed` / `policy_id` | `policy_id`, `data_product_id`, `effect` | Portal, IAM sync |

## Явно не публикуем

- Полная медицинская карта / history dump
- Сырые снимки и результаты исследований (только `finding_ref` и `artifact_ref` в защищённое хранилище)
- Коды диагнозов и клинические заключения
- Полные PAN/секреты платёжных карт