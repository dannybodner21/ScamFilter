import IdentityLookup

/// The ILMessageFilterExtension implementation.
/// This runs in a sandboxed process with NO network access.
/// It classifies incoming SMS/MMS from unknown senders.
final class MessageFilterExtension: ILMessageFilterExtension {}

// MARK: - ILMessageFilterQueryHandling

extension MessageFilterExtension: ILMessageFilterQueryHandling {

    /// Called by iOS for each incoming SMS/MMS from an unknown sender.
    func handle(
        _ queryRequest: ILMessageFilterQueryRequest,
        context: ILMessageFilterExtensionContext,
        completion: @escaping (ILMessageFilterQueryResponse) -> Void
    ) {
        let sender = queryRequest.sender ?? ""
        let body = queryRequest.messageBody ?? ""

        // Skip empty messages
        guard !body.isEmpty else {
            completion(allowResponse())
            return
        }

        let classifier = ScamClassifier()
        let result = classifier.classify(sender: sender, messageBody: body)

        let response = ILMessageFilterQueryResponse()

        switch result.category {
        case .scam:
            response.action = .junk
            if #available(iOSApplicationExtension 16.0, *) {
                response.subAction = .junkSpam
            }
            SharedDefaults.incrementStat(for: SharedDefaults.Key.scamCount)

        case .spam:
            response.action = .junk
            if #available(iOSApplicationExtension 16.0, *) {
                response.subAction = .junkSuspectedSpam
            }
            SharedDefaults.incrementStat(for: SharedDefaults.Key.spamCount)

        case .promotion:
            response.action = .promotion
            if #available(iOSApplicationExtension 16.0, *) {
                response.subAction = .promotionOther
            }
            SharedDefaults.incrementStat(for: SharedDefaults.Key.promotionCount)

        case .transaction:
            response.action = .transaction
            if #available(iOSApplicationExtension 16.0, *) {
                response.subAction = .transactionOther
            }
            SharedDefaults.incrementStat(for: SharedDefaults.Key.transactionCount)

        case .legitimate:
            response.action = .allow
            SharedDefaults.incrementStat(for: SharedDefaults.Key.allowedCount)
        }

        completion(response)
    }

    private func allowResponse() -> ILMessageFilterQueryResponse {
        let response = ILMessageFilterQueryResponse()
        response.action = .allow
        return response
    }
}
