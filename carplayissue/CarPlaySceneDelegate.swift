import CarPlay
import UIKit
import Combine

class CarPlaySceneDelegate: UIResponder, CPTemplateApplicationSceneDelegate {

    var interfaceController: CPInterfaceController?
    private var listTemplate: CPListTemplate?
    private var tab2Template: CPListTemplate?
    private var tabBarTemplate: CPTabBarTemplate?
    private var downloadedImage: UIImage?
    private var cancellables = Set<AnyCancellable>()
    private var currentRowElements: [CPListImageRowItemRowElement] = []

    private static let timestampFormatter: DateFormatter = {
        let f = DateFormatter()
        f.dateFormat = "HH:mm:ss"
        return f
    }()

    func templateApplicationScene(
        _ templateApplicationScene: CPTemplateApplicationScene,
        didConnect interfaceController: CPInterfaceController
    ) {
        self.interfaceController = interfaceController

        CarPlayStateManager.shared.$elementCount
            .dropFirst()
            .receive(on: DispatchQueue.main)
            .sink { [weak self] _ in
                self?.refreshListTemplate()
            }
            .store(in: &cancellables)

        CarPlayStateManager.shared.$lastElementUpdated
            .compactMap { $0 }
            .receive(on: DispatchQueue.main)
            .sink { [weak self] date in
                self?.updateLastElementTitle(date: date)
            }
            .store(in: &cancellables)

        CarPlayStateManager.shared.$firstElementUpdated
            .compactMap { $0 }
            .receive(on: DispatchQueue.main)
            .sink { [weak self] date in
                self?.updateFirstElementTitle(date: date)
            }
            .store(in: &cancellables)


        downloadImageAndSetupTemplates()
    }

    func templateApplicationScene(
        _ templateApplicationScene: CPTemplateApplicationScene,
        didDisconnectInterfaceController interfaceController: CPInterfaceController
    ) {
        self.interfaceController = nil
        cancellables.removeAll()
    }

    // MARK: - Helpers

    /// Construit une CPListSection contenant un CPListImageRowItem avec `count` éléments
    private func makeImageRowSection(image: UIImage, count: Int) -> CPListSection {
        let elements: [CPListImageRowItemRowElement] = (1...max(1, count)).map { index in
            CPListImageRowItemRowElement(image: image, title: "test \(index)", subtitle: nil)
        }
        currentRowElements = elements
        let rowItem = CPListImageRowItem(text: "Images (\(count))", elements: elements, allowsMultipleLines: true)
        rowItem.listImageRowHandler = { _, elementIndex, completion in
            print("tapped element \(elementIndex)")
            completion()
        }
        return CPListSection(items: [rowItem])
    }

    private func refreshListTemplate() {
        guard let image = downloadedImage, let listTemplate = listTemplate else { return }
        let count = max(1, CarPlayStateManager.shared.elementCount)
        listTemplate.updateSections([makeImageRowSection(image: image, count: count)])
    }

    private func updateLastElementTitle(date: Date) {
        guard !currentRowElements.isEmpty else { return }
        let timestamp = Self.timestampFormatter.string(from: date)
        print("Updating last element title to: \(timestamp)")
        currentRowElements[currentRowElements.count - 1].title = timestamp
        // Need to update image else title update is ignored... (An other pain point)
        currentRowElements[currentRowElements.count - 1].image = currentRowElements[currentRowElements.count - 1].image
    }

    private func updateFirstElementTitle(date: Date) {
        guard !currentRowElements.isEmpty else { return }
        let timestamp = Self.timestampFormatter.string(from: date)
        print("Updating first element title to: \(timestamp)")
        currentRowElements[0].title = timestamp
        currentRowElements[0].image = currentRowElements[0].image
    }

    private func downloadImageAndSetupTemplates() {
        let urlString = "https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcRcYUjd1FYkF04-8Vb7PKI1mGoF2quLPHKjvnR7V4ReZR8UjW-0NJ_kC7q13eISZGoTCLHaDPVbOthhH9QNq-YA0uuSUjfAoB3PPs1aXQ&s=10"

        guard let url = URL(string: urlString) else {
            setupTemplates(with: UIImage(systemName: "photo")!)
            return
        }

        URLSession.shared.dataTask(with: url) { [weak self] data, _, _ in
            let image: UIImage
            if let data = data, let downloaded = UIImage(data: data) {
                image = downloaded
            } else {
                image = UIImage(systemName: "photo")!
            }

            DispatchQueue.main.async {
                self?.setupTemplates(with: image)
            }
        }.resume()
    }

    private func setupTemplates(with image: UIImage) {
        // Stocker l'image pour les mises à jour ultérieures
        self.downloadedImage = image

        // Tab 1 : CPListImageRowItem with N CPListImageRowItemRowElement
        let count = max(1, CarPlayStateManager.shared.elementCount)
        let tab1Template = CPListTemplate(
            title: "CPListImageRowItemRowElement",
            sections: [makeImageRowSection(image: image, count: count)]
        )
        self.listTemplate = tab1Template

        // Tab 2 : CPListSection with 12 CPListItem
        let tab2Items: [CPListItem] = (1...12).map { index in
            let item = CPListItem(text: "Item \(index)", detailText: "Detail \(index)")
            item.handler = { _, completion in
                print("handler Tab 2")
                completion()
            }
            return item
        }
        let tab2Template = CPListTemplate(title: "CPListItem", sections: [CPListSection(items: tab2Items)])
        self.tab2Template = tab2Template

        // CPTabBarTemplate with 2 tabs
        let tabBar = CPTabBarTemplate(templates: [tab1Template, tab2Template])
        self.tabBarTemplate = tabBar
        interfaceController?.setRootTemplate(tabBar, animated: true)
    }
}
