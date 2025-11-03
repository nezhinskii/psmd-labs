//
//  PageEntity.swift
//  RickAndMortyApp
//
//  Created by ymayma on 03.11.2025.
//

import Foundation
import CoreData

@objc(PageEntity)
public final class PageEntity: NSManagedObject {}

extension PageEntity: Identifiable {}

extension PageEntity {
    @nonobjc public class func fetchRequest() -> NSFetchRequest<PageEntity> {
        NSFetchRequest<PageEntity>(entityName: "PageEntity")
    }
}

extension PageEntity {
    @NSManaged public var page: Int64
    @NSManaged public var characterIds: Data?
    @NSManaged public var nextURL: String?
}

extension PageEntity {
    var swiftPage: Int {
        get { Int(page) }
        set { page = Int64(newValue) }
    }
    
    var characterIdsArray: [Int] {
        get {
            guard let data = characterIds else { return [] }
            return (try? JSONDecoder().decode([Int].self, from: data)) ?? []
        }
        set {
            characterIds = try? JSONEncoder().encode(newValue)
        }
    }
}
