# ScamFilter — Technical Research

## 1. Apple SMS Filtering APIs

### IdentityLookup Framework (ILMessageFilterExtension)

The `IdentityLookup` framework provides `ILMessageFilterExtension`, introduced in **iOS 11**, which allows third-party apps to classify incoming SMS and MMS messages from unknown senders.

#### How It Works

1. When an SMS/MMS arrives from an **unknown sender** (not in Contacts), iOS invokes the registered Message Filter extension.
2. The extension receives an `ILMessageFilterQueryRequest` containing:
   - `sender` — the phone number or short code
   - `messageBody` — the full text of the message
3. The extension returns an `ILMessageFilterQueryResponse` with a classification action.

#### Available Filter Actions (iOS 16+)

| Action | Effect |
|--------|--------|
| `.allow` | Message appears in primary inbox normally |
| `.junk` | Message routed to Junk folder |
| `.promotion` | Message routed to Promotions sub-folder (iOS 14+) |
| `.transaction` | Message routed to Transactions sub-folder (iOS 14+) |

Sub-actions (iOS 16+) provide finer granularity:
- **Junk sub-actions**: `.junkOther`, `.junkSpam`, `.junkSuspectedSpam`
- **Promotion sub-actions**: `.promotionOffers`, `.promotionCoupons`, `.promotionOther`
- **Transaction sub-actions**: `.transactionFinance`, `.transactionOrder`, `.transactionReminder`, `.transactionOther`

#### Key Protocol Methods

```swift
class MessageFilterExtension: ILMessageFilterExtension {
    // Called when the system queries filter capabilities
    func handle(_ capabilitiesQueryRequest: ILMessageFilterCapabilitiesQueryRequest,
                context: ILMessageFilterExtensionContext,
                completion: @escaping (ILMessageFilterCapabilitiesQueryResponse) -> Void)

    // Called for each incoming message from unknown sender
    func handle(_ queryRequest: ILMessageFilterQueryRequest,
                context: ILMessageFilterExtensionContext,
                completion: @escaping (ILMessageFilterQueryResponse) -> Void)
}
```

#### Critical Limitations

1. **Unknown senders only** — Messages from contacts are never passed to the extension. iMessages are never filtered.
2. **No network access in offline mode** — The extension runs in a sandboxed environment. For offline filtering (our approach), NO network calls are permitted.
3. **Network extension mode** — Apple allows a "deferred to network" path where the extension can query your server, but:
   - Apple proxies ALL network requests (you never see the user's IP)
   - Apple can inspect the data sent
   - This defeats our privacy-first goal
4. **No UI in extension** — The extension is headless; all UI must be in the containing app.
5. **No inter-process communication** — The extension cannot directly communicate with the main app at filter time. Shared data must use App Groups (UserDefaults suite or shared container).
6. **Memory limits** — Extensions have strict memory limits (~6 MB). Models must be small.

#### Entitlement Requirements

- **No special entitlement needed** for basic SMS filtering via ILMessageFilterExtension.
- The extension uses `NSExtensionPointIdentifier: com.apple.identitylookup.message-filter` in its Info.plist.
- The user must manually enable the filter in: **Settings → Messages → Unknown & Spam → SMS Filtering → [Your App]**.
- No Apple review board approval needed beyond standard App Store review.

#### iOS Version Requirements

| Feature | Minimum iOS |
|---------|-------------|
| Basic SMS filtering (allow/junk) | iOS 11 |
| Sub-categories (promotion/transaction) | iOS 14 |
| Sub-actions (spam, offers, finance, etc.) | iOS 16 |

**Our target: iOS 16+** to leverage the full sub-action taxonomy.

---

## 2. On-Device ML Options

### Option A: Natural Language Framework (NLModel)

Apple's `NaturalLanguage` framework provides `NLModel`, which wraps a Core ML text classifier for easy text classification.

```swift
import NaturalLanguage
let model = try NLModel(mlModel: SpamClassifier().model)
let label = model.predictedLabel(for: "You won $1000! Click here")
// label == "spam"
```

**Pros:**
- Native Apple framework, optimized for text
- Simple API — one line to classify
- Handles tokenization internally
- Small model sizes (often < 5 MB for text classifiers)

**Cons:**
- Limited to text classification (no custom feature engineering)
- Less control over preprocessing

### Option B: Core ML (MLModel)

Direct Core ML integration for more control:

```swift
import CoreML
let model = try SpamClassifier(configuration: MLModelConfiguration())
let prediction = try model.prediction(text: messageBody)
// prediction.label, prediction.labelProbability
```

**Pros:**
- Full control over model architecture
- Can use custom features beyond raw text
- Supports various model types (neural networks, tree ensembles, etc.)

**Cons:**
- More complex integration
- Must handle text preprocessing manually if not using NLModel wrapper

### Option C: CreateML for Training

Apple's `CreateML` framework (macOS only) can train text classifiers:

```swift
import CreateML
let data = try MLDataTable(contentsOf: trainingDataURL)
let classifier = try MLTextClassifier(trainingData: data, textColumn: "text", labelColumn: "label")
try classifier.write(to: outputModelURL)
```

Training data format (JSON):
```json
[
  {"text": "You won a free iPhone!", "label": "scam"},
  {"text": "Your package is on the way", "label": "legitimate"},
  {"text": "URGENT: verify your bank account", "label": "scam"}
]
```

### Available Training Datasets

| Dataset | Size | Source |
|---------|------|--------|
| UCI SMS Spam Collection | 5,574 messages | UCI ML Repository |
| Kaggle SMS Spam | ~5,000+ messages | Kaggle |
| Enron Email Dataset | 500K+ emails | CMU (adaptable) |
| Custom scam SMS datasets | Various | Research papers |

The UCI SMS Spam Collection is the gold standard — 5,574 SMS messages labeled as "ham" or "spam". We can augment this with custom scam patterns.

### Recommended Approach: Hybrid

1. **NLModel wrapper** around a CreateML-trained text classifier for the ML layer
2. **Heuristic rules engine** as a fast pre-filter and confidence booster
3. **Feature extraction** layer that identifies structural scam indicators (URLs, urgency patterns, impersonation attempts)

The heuristic layer catches obvious scams instantly; the ML model handles nuanced cases.

### Model Size Constraints

The Message Filter extension has ~6 MB memory limit. A CreateML text classifier typically weighs 1-5 MB, which fits within the constraint. We should target < 2 MB for the model to leave room for runtime memory.

---

## 3. Competitive Landscape

### Robokiller
- **Approach**: ML-based predictive algorithms + global database of 1.5B+ known spam numbers
- **SMS filtering**: Checks incoming messages against known spam activity, blocks from suspicious numbers, scans for scam keywords
- **Monetization**: Subscription ($4.99/mo or $39.99/yr)
- **Limitation**: Requires network access for database lookups; privacy concerns with server-side analysis
- **Rating**: 4.3 stars, millions of downloads

### Truecaller
- **Approach**: Community-reported spam database + caller ID
- **SMS filtering**: Cross-references against massive user-contributed database
- **Monetization**: Freemium + Premium subscription ($2.99/mo)
- **Limitation**: Relies on user reports (reactive, not predictive); privacy concerns — uploads user contacts to build database
- **Rating**: 4.5 stars, 400M+ users globally

### SMS Shield / VeroSMS / Bouncer
- **Approach**: User-defined keyword/regex filters (local processing)
- **SMS filtering**: Matches against user-configured blacklists
- **Monetization**: One-time purchase ($0.99-$2.99)
- **Limitation**: No intelligence — users must manually define rules; no ML

### Our Differentiation

| Feature | Robokiller | Truecaller | Bouncer | **ScamFilter** |
|---------|-----------|------------|---------|-------------|
| Privacy (no data leaves device) | ❌ | ❌ | ✅ | ✅ |
| ML-powered detection | ✅ | ❌ | ❌ | ✅ |
| Works offline | ❌ | ❌ | ✅ | ✅ |
| No subscription needed | ❌ | ❌ | ✅ | ✅ |
| Comprehensive heuristic rules | ✅ | ❌ | ❌ | ✅ |
| Sub-category sorting | ❌ | ❌ | ❌ | ✅ |

**ScamFilter's unique value**: The only SMS filter that combines ML-powered scam detection with complete on-device privacy. No data ever leaves the device, no subscription required, works fully offline.

### App Store Rules for SMS Filtering Apps

Per Apple's App Review Guidelines:
1. Apps with call/SMS blocking must **clearly identify these features** in marketing text
2. Must **explain the criteria** for blocked/spam lists
3. Data accessed via filtering APIs may **NOT be used for tracking, profiling, or selling**
4. Apps enabling anonymous/prank messaging will be **rejected**
5. Standard App Store review process applies — no special review board

---

## 4. Architecture Decision

### Chosen Architecture: **On-Device Only (Offline)**

```
┌─────────────────────────────────────────────┐
│                  iOS Device                  │
│                                             │
│  ┌─────────────────────────────────────┐    │
│  │        Messages App (iOS)           │    │
│  │  ┌───────────────────────────────┐  │    │
│  │  │ Unknown sender SMS received   │  │    │
│  │  └──────────┬────────────────────┘  │    │
│  └─────────────┼───────────────────────┘    │
│                │                             │
│                ▼                             │
│  ┌─────────────────────────────────────┐    │
│  │  ScamFilter Extension (sandboxed)   │    │
│  │                                     │    │
│  │  ┌──────────────────────────────┐   │    │
│  │  │  1. Heuristic Rules Engine   │   │    │
│  │  │  (fast pattern matching)     │   │    │
│  │  └──────────┬───────────────────┘   │    │
│  │             │                       │    │
│  │             ▼                       │    │
│  │  ┌──────────────────────────────┐   │    │
│  │  │  2. ML Classifier (NLModel)  │   │    │
│  │  │  (on-device Core ML model)   │   │    │
│  │  └──────────┬───────────────────┘   │    │
│  │             │                       │    │
│  │             ▼                       │    │
│  │  ┌──────────────────────────────┐   │    │
│  │  │  3. Score Aggregator         │   │    │
│  │  │  → .allow / .junk / etc.     │   │    │
│  │  └──────────────────────────────┘   │    │
│  └─────────────────────────────────────┘    │
│                                             │
│  ┌─────────────────────────────────────┐    │
│  │  ScamFilter App (main target)       │    │
│  │  - Onboarding & setup instructions  │    │
│  │  - Privacy policy                   │    │
│  │  - Filtering statistics             │    │
│  │  - (Future: model updates via       │    │
│  │    app update, not network)         │    │
│  └─────────────────────────────────────┘    │
└─────────────────────────────────────────────┘
```

### Why On-Device Only

| Consideration | On-Device | Network Hybrid | Server-Based |
|--------------|-----------|----------------|--------------|
| Privacy | ✅ Perfect | ⚠️ Hashed data sent | ❌ Content sent |
| Latency | ✅ Instant | ⚠️ Network delay | ❌ Network delay |
| Offline support | ✅ Always works | ⚠️ Degraded | ❌ No filtering |
| Accuracy | ⚠️ Good (model + rules) | ✅ Better (cloud ML) | ✅ Best |
| Infrastructure cost | ✅ Zero | ❌ Server costs | ❌ Server costs |
| App Store approval | ✅ Simple | ⚠️ Privacy scrutiny | ❌ Privacy concerns |

The privacy-first constraint makes on-device the clear winner. The hybrid approach of heuristic rules + on-device ML model achieves high accuracy without any network dependency.

### Data Flow

1. SMS arrives from unknown sender → iOS invokes extension
2. Extension receives `ILMessageFilterQueryRequest` (sender + body)
3. **Heuristic engine** runs regex/pattern checks (< 1ms)
4. **ML classifier** runs NLModel prediction (< 10ms)
5. **Score aggregator** combines results → returns `ILMessageFilterQueryResponse`
6. iOS routes message to appropriate folder (Inbox / Junk / Promotions / Transactions)
7. Stats written to shared `UserDefaults` (App Groups) for main app display
8. **No data stored, no data transmitted** — message content is never persisted

### Shared Data via App Groups

The extension and main app share data through an App Group container:
- `UserDefaults(suiteName: "group.com.scamfilter.shared")` for statistics
- Stats only: counts of filtered messages by category, no message content ever stored
