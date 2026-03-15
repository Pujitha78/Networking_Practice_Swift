
import Foundation


extension Encodable
{
    func convertToURLQueryItems() -> [URLQueryItem]?
    {
        do {
            let encoder = try JSONEncoder().encode(self)
            let requestDictionary = (try? JSONSerialization.jsonObject(with: encoder, options: .allowFragments)).flatMap{$0 as? [String: Any?]}

            if(requestDictionary != nil)
            {
                var queryItems: [URLQueryItem] = []

                requestDictionary?.forEach({ (key, value) in

                    if(value != nil)
                    {
                        let strValue = value as? String
                        if(strValue != nil && strValue?.count != 0)
                        {
                            queryItems.append(URLQueryItem(name: key, value: strValue))
                        }
                    }
                })

                return queryItems
            }


        } catch let error {
            debugPrint(error)
        }

        return nil
    }
}

struct SmartPhoneResourceAccessor
{
    private let httpUtility = HttpUtility()

    func getSmartPhones(request: SmartPhoneRequest, completionHandler: @escaping(_ result: PhoneResponse?) -> Void)
    {
        let smartPhoneEndpoint = URL(string: "\(Endpoints.baseUrl)\(Endpoints.smartPhonePath)")!

        var components = URLComponents(url: smartPhoneEndpoint, resolvingAgainstBaseURL: false)
        components?.queryItems = request.convertToURLQueryItems()

        httpUtility.getApiData(requestUrl: (components?.url!)!, resultType: PhoneResponse.self) { (response) in

            _ = completionHandler(response)
        }
    }
}

func createPercentageEncodedString(from value: String) -> String?
{
    return value.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed)
}
