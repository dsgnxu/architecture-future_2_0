# Bounded Contexts — «Будущее 2.0»

## Карта контекстов

| Bounded Context | Тип поддомена | Подразделение / продукт | Ответственность | Отношения |
| --- | --- | --- | --- | --- |
| **Clinical Care** | Core | Клиники | Пациенты, визиты, назначения, медкарты, заказы исследований, склад клиники | Upstream (OHS/PL) для AI и Fintech; публикует псевдонимизированные операционные факты в Analytics |
| **Fintech Banking** | Core (отдельная лицензия) | Банк | Клиенты банка, счета, инвойсы, кредиты, платежи | Потребляет `PatientRegistered` и `EncounterBillableReady` через ACL; публикует `CustomerLinkedToSubject` в Clinical |
| **AI Diagnostics** | Core | ИИ-компания | Инференс, findings, релизы и качество моделей | Downstream к Clinical (`StudyRequested`); публикует `StudyAiCompleted` / `StudyAiFailed` обратно |
| **Partner Ecosystem** | Supporting | Фарма + электроника | Контракты, поставки, телеметрия оборудования | ACL к внешним ERP / MQTT; публикует события поставок и устройств в Clinical и Analytics |
| **Identity & Access** | Generic | Головной офис / платформа | Субъекты, роли, согласия | Shared Kernel: стабильный `SubjectId`; события согласий `ConsentGranted` / `ConsentRevoked` |
| **Analytics & Data Products** | Supporting | Data platform | Витрины KPI, self-service, политики доступа | Conformist к событиям доменов; **без** медкарт и результатов исследований в витрине |
