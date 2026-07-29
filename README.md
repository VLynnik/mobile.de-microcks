# mobile.de Seller API — Microcks Mock Server

Полнофункциональный мок-сервер для тестирования [mobile.de Seller API](https://services.mobile.de/docs/seller-api.html) на базе [Microcks](https://microcks.io).

Спецификация максимально приближена к [официальному OpenAPI](https://services.mobile.de/seller-api/openapi.json) с критическими исправлениями:

| Что исправлено | Было (офиц. spec) | Стало (наш mock) |
|---|---|---|
| Тип топлива | `type: string` (без значений) | `enum: [PETROL, DIESEL, ELECTRIC, HYBRID, PLUGIN_HYBRID, LPG, CNG, HYDROGEN, ETHANOL]` |
| Коробка передач | `type: string` | `enum: [MANUAL_GEAR, AUTOMATIC_GEAR, SEMI_AUTOMATIC]` |
| Цвет кузова | `exteriorColor: string` | `enum: [BLACK, BLUE, BROWN, ...]` (14 цветов) |
| Состояние | `condition: string` | `enum: [NEW, USED, PRE_REGISTRATION, DEMONSTRATION]` |
| Категория | `category: string` | `enum: [Saloon, Estate, SmallCar, Van, SportsCar, ...]` |
| Класс ТС | `vehicleClass: string` | `enum: [Car, Motorbike, Van, Truck, Bus, Tractor, Other]` |
| Привод | `driveType: string` | `enum: [FRONT_WHEEL_DRIVE, REAR_WHEEL_DRIVE, ALL_WHEEL_DRIVE]` |
| Экокласс | `emissionClass: string` | `enum: [EURO1..EURO7]` |
| Цена | `Price: {}` без type | Добавлены `type: FIXED/ON_REQUEST`, `dealerPriceGross/Net` |
| Расход (WLTP) | `Consumptions: {}` | Полная структура: `fuel/power → city/suburban/rural/highway/combined` |
| Выбросы | `Emissions: {}` | `combined/discharged → co2, co2Class (A+..G)` |
| Статистика | `Statistic: {}` | `impressions, parkings, emails, prints, calls` |
| Рейтинг цены | `PriceRating: {}` | `label (VERY_GOOD..VERY_HIGH), labelRanges[], reasons[]` |
| Feature flags | Отсутствовали | 30+ boolean: `abs, esp, navigationSystem, heatedSeats, ...` |
| Покрытие | ~15 endpoints | **~50 endpoints** включая ratings, quality-check, auto-panorama |

## Быстрый старт

```bash
# 1. Запустить Microcks
docker compose up -d

# 2. Подождать ~30 секунд (healthcheck)

# 3. Импортировать spec и Postman коллекцию
chmod +x scripts/import-to-microcks.sh
./scripts/import-to-microcks.sh
```

## Доступ

| Сервис | URL |
|--------|-----|
| Microcks UI | http://localhost:8585 |
| Mock API base | `http://localhost:8585/rest/mobile.de+Seller+API/1.0.0` |

## Тестовые запросы

```bash
BASE="http://localhost:8585/rest/mobile.de+Seller+API/1.0.0"

# ── Sellers ──
curl "$BASE/sellers"                        # Все продавцы
curl "$BASE/sellers/12345"                  # Дилер (Autohaus Müller)
curl "$BASE/sellers/67890"                  # Частный продавец (Anna Schmidt)
curl "$BASE/sellers/12345/feature-settings" # Настройки фич
curl "$BASE/sellers/12345/multi-locations"  # Мультилокации

# ── Contacts ──
curl "$BASE/sellers/12345/individual-contacts"

# ── Ads ──
curl "$BASE/sellers/12345/ads"              # Все объявления
curl "$BASE/sellers/12345/ads/100001"       # BMW 320d xDrive (Diesel)
curl "$BASE/sellers/12345/ads/100002"       # Tesla Model 3 (Electric)
curl "$BASE/sellers/12345/ads/100003"       # BMW R 1250 GS (Motorrad)

# ── Create Ad (динамический ответ — echo из request body) ──
curl -X POST -H "Content-Type: application/vnd.de.mobile.api+json" \
  -d '{
    "vehicleClass": "Car",
    "category": "Saloon",
    "make": "Audi",
    "model": "A4 Avant 40 TDI",
    "condition": "USED",
    "fuel": "DIESEL",
    "gearbox": "AUTOMATIC_GEAR",
    "price": "34900",
    "mileage": 42000,
    "power": 150
  }' "$BASE/sellers/12345/ads"

# ── Update / Delete ──
curl -X PUT -H "Content-Type: application/vnd.de.mobile.api+json" \
  -d '{"vehicleClass":"Car","category":"Saloon","make":"BMW","model":"320d","condition":"USED","fuel":"DIESEL","gearbox":"AUTOMATIC_GEAR","price":"27500"}' \
  "$BASE/sellers/12345/ads/100001"
curl -X DELETE "$BASE/sellers/12345/ads/100001"

# ── Renewal ──
curl -X POST "$BASE/sellers/12345/ads/100001/vehicle-attribute/renewal-date"

# ── Images ──
curl "$BASE/sellers/12345/ads/100001/images"

# ── Auto Panorama ──
curl "$BASE/sellers/12345/ads/100001/auto-panorama/interior"
curl "$BASE/sellers/12345/ads/100001/auto-panorama/exterior"

# ── Price Rating & Statistics ──
curl "$BASE/sellers/12345/ads/100001/price-rating"
curl "$BASE/sellers/12345/ads/100001/statistic"

# ── Quality Check ──
curl "$BASE/sellers/12345/ads/quality-check"
curl "$BASE/sellers/12345/ads/100001/quality-check"

# ── Leasing ──
curl "$BASE/sellers/12345/ads/100001/leasing"

# ── Direct Offer ──
curl "$BASE/sellers/12345/ads/100001/direct-offer"

# ── Ratings ──
curl "$BASE/sellers/12345/rating/overview"
curl "$BASE/sellers/12345/rating/ratings"
curl "$BASE/sellers/12345/rating/invites"

# ── Account ──
curl "$BASE/sellers/12345/self-upload-account"
```

## Полная таблица endpoints

| Метод | Путь | Описание |
|-------|------|----------|
| **Sellers** | | |
| `GET` | `/sellers` | Список продавцов |
| `GET` | `/sellers/{sellerId}` | Детали продавца |
| `GET` | `/sellers/{sellerId}/feature-settings` | Настройки фич |
| `GET` | `/sellers/{sellerId}/multi-locations` | Мультилокации |
| **Contacts** | | |
| `GET` | `/sellers/{sellerId}/individual-contacts` | Список контактов |
| `POST` | `/sellers/{sellerId}/individual-contacts` | Создать контакт |
| `PUT` | `/sellers/{sellerId}/individual-contacts/{contactId}` | Обновить контакт |
| `DELETE` | `/sellers/{sellerId}/individual-contacts/{contactId}` | Удалить контакт |
| **Ads** | | |
| `GET` | `/sellers/{sellerId}/ads` | Список объявлений |
| `POST` | `/sellers/{sellerId}/ads` | Создать объявление |
| `GET` | `/sellers/{sellerId}/ads/{adId}` | Получить объявление |
| `PUT` | `/sellers/{sellerId}/ads/{adId}` | Обновить объявление |
| `DELETE` | `/sellers/{sellerId}/ads/{adId}` | Удалить объявление |
| `POST` | `/sellers/{sellerId}/ads/{adId}/vehicle-attribute/renewal-date` | Продлить |
| **Images** | | |
| `POST` | `/images` | Глобальная загрузка фото |
| `GET` | `/sellers/{sellerId}/ads/{adId}/images` | Список фото |
| `PUT` | `/sellers/{sellerId}/ads/{adId}/images` | Обновить фото |
| `POST` | `/sellers/{sellerId}/ads/{adId}/images` | Загрузить фото |
| `DELETE` | `/sellers/{sellerId}/ads/{adId}/images` | Удалить все фото |
| **Auto Panorama** | | |
| `POST` | `.../auto-panorama/interior-image` | Загрузить панораму интерьера |
| `GET` | `.../auto-panorama/interior` | Получить панораму интерьера |
| `PUT` | `.../auto-panorama/interior` | Обновить панораму интерьера |
| `DELETE` | `.../auto-panorama/interior` | Удалить панораму интерьера |
| `POST` | `.../auto-panorama/exterior-image` | Загрузить панораму экстерьера |
| `GET` | `.../auto-panorama/exterior` | Получить панораму экстерьера |
| `PUT` | `.../auto-panorama/exterior` | Обновить панораму экстерьера |
| `DELETE` | `.../auto-panorama/exterior` | Удалить панораму экстерьера |
| **Statistics & Price Rating** | | |
| `GET` | `/sellers/{sellerId}/ads/{adId}/price-rating` | Ценовой рейтинг |
| `POST` | `/sellers/{sellerId}/ads/price-rating` | Превью рейтинга |
| `GET` | `/sellers/{sellerId}/ads/{adId}/statistic` | Статистика |
| **Quality Check** | | |
| `GET` | `/sellers/{sellerId}/ads/quality-check` | Качество (список) |
| `GET` | `/sellers/{sellerId}/ads/{adId}/quality-check` | Качество (одно) |
| `POST` | `.../quality-check/dealer-feedback/images` | Фидбек по фото |
| **Leasing** | | |
| `GET` | `/sellers/{sellerId}/ads/{adId}/leasing` | Получить лизинг |
| `PUT` | `/sellers/{sellerId}/ads/{adId}/leasing` | Обновить лизинг |
| `DELETE` | `/sellers/{sellerId}/ads/{adId}/leasing` | Удалить лизинг |
| **Direct Offer** | | |
| `GET` | `/sellers/{sellerId}/ads/{adId}/direct-offer` | Получить предложение |
| `PUT` | `/sellers/{sellerId}/ads/{adId}/direct-offer` | Создать/обновить |
| **Ratings** | | |
| `GET` | `/sellers/{sellerId}/rating/overview` | Обзор рейтинга |
| `GET` | `/sellers/{sellerId}/rating/ratings` | Список оценок |
| `GET` | `/sellers/{sellerId}/rating/ratings/{ratingId}` | Одна оценка |
| `PUT` | `.../rating/ratings/{ratingId}/comment` | Ответить на оценку |
| `GET` | `/sellers/{sellerId}/rating/invites` | Приглашения |
| `GET` | `/sellers/{sellerId}/rating/invites/{adId}` | Одно приглашение |
| `POST` | `/sellers/{sellerId}/rating/invites/{adId}` | Отправить приглашение |
| **Account** | | |
| `POST` | `/sellers/{sellerId}/battery-health-certificate` | Загрузить сертификат батареи |
| `GET` | `/sellers/{sellerId}/self-upload-account` | Получить self-upload аккаунт |
| `POST` | `/sellers/{sellerId}/self-upload-account` | Создать аккаунт |
| `DELETE` | `/sellers/{sellerId}/self-upload-account` | Удалить аккаунт |

## Enum-значения (справочник)

### vehicleClass
`Car` | `Motorbike` | `Van` | `Truck` | `Bus` | `Tractor` | `Other`

### category
`Saloon` | `Estate` | `SmallCar` | `Van` | `SportsCar` | `Offroad` | `Motorcycle` | `Truck` | `Bus` | `Cabrio` | `Coupe` | `Limousine` | `StationWagon` | `Other`

### fuel
`PETROL` | `DIESEL` | `ELECTRIC` | `HYBRID` | `PLUGIN_HYBRID` | `LPG` | `CNG` | `HYDROGEN` | `ETHANOL`

### gearbox
`MANUAL_GEAR` | `AUTOMATIC_GEAR` | `SEMI_AUTOMATIC`

### condition
`NEW` | `USED` | `PRE_REGISTRATION` | `DEMONSTRATION`

### exteriorColor
`BLACK` | `BLUE` | `BROWN` | `GOLD` | `GREEN` | `GREY` | `ORANGE` | `RED` | `SILVER` | `WHITE` | `YELLOW` | `BEIGE` | `VIOLET` | `BRONZE`

### interiorColor
`BLACK` | `BEIGE` | `BROWN` | `GREY` | `RED` | `BLUE` | `WHITE` | `OTHER`

### interiorType
`LEATHER` | `CLOTH` | `ALCANTARA` | `LEATHER_CLOTH` | `VELOUR` | `OTHER`

### driveType
`FRONT_WHEEL_DRIVE` | `REAR_WHEEL_DRIVE` | `ALL_WHEEL_DRIVE`

### emissionClass
`EURO1` | `EURO2` | `EURO3` | `EURO4` | `EURO5` | `EURO6` | `EURO6D` | `EURO6E` | `EURO7`

### emissionSticker
`GREEN` | `YELLOW` | `RED` | `NONE`

### Seller type
`DEALER` | `FOR_SALE_BY_OWNER`

### Price type
`FIXED` | `ON_REQUEST`

### bookedAdFeatures
`PAGE_ONE_AD` | `EYE_CATCHER` | `TOP_OF_PAGE` | `RED_PENCIL` | `EBAYK_EXPORT` | `KLEINANZEIGEN_EXPORT` | `AD_TURBO`

### PriceRating label
`VERY_GOOD` | `GOOD` | `FAIR` | `HIGH` | `VERY_HIGH`

### Leasing type
`KM_LEASING` | `RESIDUAL_VALUE_LEASING`

### Boolean feature flags (30+)
`abs` | `esp` | `navigationSystem` | `alloyWheels` | `immobilizer` | `centralLocking` | `electricWindows` | `airConditioning` | `climateControl` | `heatedSeats` | `panoramaRoof` | `slidingRoof` | `parkingSensors` | `cruiseControl` | `xenonLights` | `ledHeadlights` | `fogLights` | `daytimeRunningLights` | `trailerCoupling` | `dabRadio` | `bluetooth` | `appleCarplay` | `androidAuto` | `laneAssist` | `blindSpotMonitor` | `adaptiveCruiseControl` | `heatedWindshield` | `startStopSystem` | `leatherSeats` | `electricSeats` | `seatHeating` | `seatVentilation` | `headUpDisplay` | `ambientLighting` | `keylessGo` | `touchscreen` | `soundSystem`

## Как работает маршрутизация в Microcks

Microcks использует **совпадающие ключи examples** для маршрутизации:

```yaml
# Параметр пути — ключ "dealer_1" → sellerId=12345
parameters:
  - name: sellerId
    examples:
      dealer_1:
        value: "12345"

# Ответ с тем же ключом → Microcks направит sellerId=12345 сюда
responses:
  '200':
    examples:
      dealer_1:
        value: { ... данные дилера ... }
```

### Динамические ответы

Для POST-операций поддерживаются шаблоны:

```yaml
# Ответ возвращает данные из запроса + рандомный ID
value: |-
  {
    "mobileAdId": "{{ randomInt(100000, 999999) }}",
    "make": "{{ request.body/make }}",
    "model": "{{ request.body/model }}",
    "price": "{{ request.body/price }}",
    "creationDate": "{{ now() }}"
  }
```

## Тестовые данные

| ID | Что |
|---|---|
| Seller `12345` | Autohaus Müller GmbH (дилер, Berlin) |
| Seller `67890` | Anna Schmidt (частный, München) |
| Ad `100001` | BMW 320d xDrive M Sport (Diesel, 35k km, €28,900) |
| Ad `100002` | Tesla Model 3 Long Range (Electric, 18k km, €42,500) |
| Ad `100003` | BMW R 1250 GS Adventure (Motorrad, 12k km, €18,900) |

## Структура проекта

```
├── docker-compose.yml              # Microcks (microcks-uber)
├── .env                            # Порт Microcks
├── api/
│   └── mobile-de-seller-api.yaml   # OpenAPI 3.0 (~1300 строк, ~50 endpoints)
├── postman/
│   └── mobile-de-seller-api.postman_collection.json
├── scripts/
│   └── import-to-microcks.sh       # Импорт + тестовые curl-команды
└── README.md
```

## Кастомизация

### Добавить новый тестовый сценарий

1. Добавить новый `example` с уникальным ключом в `api/mobile-de-seller-api.yaml`
2. Переимпортировать: `./scripts/import-to-microcks.sh`

### Редактировать через Microcks UI

1. Открыть http://localhost:8585
2. Выбрать "mobile.de Seller API"
3. Вкладка **Mocks** → редактировать примеры ответов

## Остановка

```bash
docker compose down          # остановить
docker compose down -v       # остановить и удалить данные
```

## Troubleshooting

**Microcks не стартует:**
```bash
docker compose logs microcks
# Проверить healthcheck: curl http://localhost:8585/api/health
```

**Импорт не работает:**
```bash
# Проверить что порт правильный
echo $MICROCKS_HTTP_PORT
# По умолчанию используется 8585 (из .env)
```

**Mock не отвечает:**
```bash
# Проверить что spec импортирован
curl http://localhost:8585/api/services
# Найти API в списке, проверить service name
```

**Неправильный ответ:**
```bash
# Проверить dispatch: sellerId/adId должны совпадать с example keys
# 12345 → dealer_1, 67890 → private_1
# 100001 → ad_1, 100002 → ad_2, 100003 → ad_3
```
