//
//  ContentView.swift
//  mymon
//
//  Created by John M Clayton on 8/27/22.
//

import SwiftUI
import CoreData
import SwiftUIWebView
import HomeKit
import EventKit
import Foundation

import Foundation

// Define the model to match the JSON structure
struct User: Codable {
    let id: Int
    let name: String
    let username: String
    let email: String
}

class MyMon {
    var timer: Timer?
    var today = Date()
    init() {
        timer = Timer.scheduledTimer(withTimeInterval: 86400.0, repeats: true) { timer in
            self.today = Date()
            print("Timer fired! \(self.today)")
        }
    }
    func getToday() -> String {
        print(self.today)
        return "today"
    }
}

//Here's a simple Swift code snippet using URLSession and Timer to refresh a REST API call every 5 minutes:
class APIRefresher {

    var timer: Timer?
    var user: User?

    /*fetchUsers { users, error in
        if let error = error {
            print("Error: \(error)")
        } else if let users = users {
            for user in users {
                print("User: \(user.name), Email: \(user.email)")
            }
        }*/
    func startRefreshing() {
        // Refresh immediately
        fetchAPIData()

        timer = Timer.scheduledTimer(withTimeInterval: 86400.0, repeats: true) { [weak self] _ in
            self?.fetchAPIData()
        }
    }

    func stopRefreshing() {
        timer?.invalidate()
        timer = nil
    }

    func fetchAPIDataTest() -> String {
        return "test"
    }

    func fetchAPIData(/*completion: @escaping ([User]?, Error?) -> Void*/) -> String {
        guard let url = URL(string: "https://www.apple.com/support/systemstatus/data/developer/system_status_en_US.js") else { return "failed"}

        let task = URLSession.shared.dataTask(with: url) { data, response, error in
            if let error = error {
                print("Error fetching data: \(error)")
                return
            }

            if let data = data {
                // Process the data
                print("Received data: \(data)")
            }
/*
            do {
                let users = try JSONDecoder().decode([User].self, from: data)
                completion(users, nil)
            } catch {
                print("Error decoding JSON: \(error)")
                completion(nil, error)
            }
 */
        }

        task.resume()
        return "Got here!!"
     }
}

struct ContentView: View {
    @Environment(\.managedObjectContext) private var viewContext
    @State private var action = WebViewAction.idle
    @State private var state = WebViewState.empty
    @State private var address = "https://www.mark-clayton.com/users/login.php"

    @FetchRequest(
        sortDescriptors: [NSSortDescriptor(keyPath: \Item.timestamp, ascending: true)],
        animation: .default)
    private var items: FetchedResults<Item>
    let mymon = MyMon()
    let refresher = APIRefresher()

    var body: some View {
        HStack {
            VStack() {
                WebView(action: $action, state: $state)
                Button("Go") {
                    if let url = URL(string: address) {
                        action = .load(URLRequest(url: url))
                    }
                }
                Text(getCalendarEvents())
                Text(getAppleServicesStatus())
                Text(Date.now, format: .dateTime.day().month(.abbreviated).hour().minute())
                Text(refresher.fetchAPIData())
                Text(mymon.getToday())
            }
        }
    }

    private func getAppleServicesStatus() -> String {
        // Define the URL you want to fetch data from
        if let url = URL(string: "https://www.apple.com/support/systemstatus/data/system_status_en_US.js") {
            // Create a URL session
            let session = URLSession.shared

            // Create a data task to fetch the data
            let task = session.dataTask(with: url) { data, response, error in
                // Check for errors
                if let error = error {
                    print("Error: \(error.localizedDescription)")
                }

                // Ensure there is data returned from this HTTP response
                guard let data = data else {
                    print("No data returned")
                    return
                }

                // Try to decode the JSON data
                do {
                    if let json = try JSONSerialization.jsonObject(with: data, options: []) as? [String: Any] {
                        // Access your JSON data
                        print("JSON data: \(json)")
                    }
                } catch let parseError as NSError {
                    print("JSONSerialization error: \(parseError.localizedDescription)")
                    return
                }
            }

            // Start the data task
            task.resume()
        }
        return "something"
    }

    private func addItem() {
        withAnimation {
            let newItem = Item(context: viewContext)
            newItem.timestamp = Date()

            do {
                try viewContext.save()
            } catch {
                // Replace this implementation with code to handle the error appropriately.
                // fatalError() causes the application to generate a crash log and terminate. You should not use this function in a shipping application, although it may be useful during development.
                let nsError = error as NSError
                fatalError("Unresolved error \(nsError), \(nsError.userInfo)")
            }
        }
    }

    private func deleteItems(offsets: IndexSet) {
        withAnimation {
            offsets.map { items[$0] }.forEach(viewContext.delete)

            do {
                try viewContext.save()
            } catch {
                // Replace this implementation with code to handle the error appropriately.
                // fatalError() causes the application to generate a crash log and terminate. You should not use this function in a shipping application, although it may be useful during development.
                let nsError = error as NSError
                fatalError("Unresolved error \(nsError), \(nsError.userInfo)")
            }
        }
    }

    private func getCalendarEvents() -> String {

        let eventStore = EKEventStore()
        @State var events: [EKEvent]? = nil

        // Request access to reminders.
        eventStore.requestAccess(to: .event) { granted, error in
            if granted {
                print("Access granted.")
                //let endDate = Date().addingTimeInterval(60 * 60 * 24 * 7) // 7 days from now
                //let predicate = eventStore.predicateForEvents(withStart: Date(), end: endDate, calendars: nil)
                //events = eventStore.events(matching: predicate)
        // Handle the response to the request.
                switch EKEventStore.authorizationStatus(for: .event) {
                    case .authorized:
                        print("Access authorized")

                    case .denied:
                        print("Access denied")
                        
                    case .notDetermined:
                        eventStore.requestAccess(to: .event, completion: {
                            (granted, error) in
                            if granted {
                                print("granted \(granted)")
                                
                            }else {
                                print("error \(String(describing: error))")
                            }
                        })
                    default:
                        print("Case default")
                }
                
                let sources = eventStore.sources
                for source in sources {
                    print(source.title)
                    for calendar in source.calendars(for: .event){
                        print(calendar.title)
                    }
                }

                // create dates
                let startDate = Date()
                let endDate = Date().addingTimeInterval(86400*30) // 7 days from now

                let calendars = eventStore.calendars(for: .event)
                print(calendars)
                let predicate = eventStore.predicateForEvents(withStart: startDate, end: endDate, calendars: calendars)
                events = eventStore.events(matching: predicate)
                print(events)

                // Get the appropriate calendar.
                let calendar = Calendar.current
                @State var store: [EKEvent]? = nil
                // Create the start date components
                var oneDayAgoComponents = DateComponents()
                oneDayAgoComponents.day = -1
                let oneDayAgo = calendar.date(byAdding: oneDayAgoComponents, to: Date(), wrappingComponents: false)

                // Create the end date components.
                var oneWeekFromNowComponents = DateComponents()
                oneWeekFromNowComponents.day = 7
                let oneWeekFromNow = calendar.date(byAdding: oneWeekFromNowComponents, to: Date(), wrappingComponents: false)


                // Create the predicate from the event store's instance method.
                var predicate2: NSPredicate? = nil
                if let anAgo = oneDayAgo, let aNow = oneWeekFromNow {
                    predicate2 = eventStore.predicateForEvents(withStart: anAgo, end: aNow, calendars: nil)
                }

                // Fetch all events that match the predicate.
                var events: [EKEvent]? = nil
                if let aPredicate = predicate2 {
                    events = eventStore.events(matching: aPredicate)
                    print(events![0].title)
                    print(events!)
                }
            } else {
                // Handle access denied error
                //return "calendar access failed"
                print("Access denied.")
            }
        }
        return "got here!"
    }
}

private let itemFormatter: DateFormatter = {
    let formatter = DateFormatter()
    formatter.dateStyle = .short
    formatter.timeStyle = .medium
    return formatter
}()


struct ContentView_Previews: PreviewProvider {
    static var previews: some View {
        ContentView().environment(\.managedObjectContext, PersistenceController.preview.container.viewContext)
    }
}
