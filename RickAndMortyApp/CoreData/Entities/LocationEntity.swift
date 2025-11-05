//
//  LocationEntity.swift
//  RickAndMortyApp
//
//  Created by ymayma on 03.11.2025.
//

import Foundation
import CoreData

@objc(LocationEntity)
public final class LocationEntity: NSManagedObject {}

extension LocationEntity: Identifiable {}

extension LocationEntity {
    @nonobjc public class func fetchRequest() -> NSFetchRequest<LocationEntity> {
        NSFetchRequest<LocationEntity>(entityName: "LocationEntity")
    }
}

extension LocationEntity {
    @NSManaged public var id: Int64
    @NSManaged public var name: String
    @NSManaged public var type: String
    @NSManaged public var dimension: String
}

extension LocationEntity {
    var swiftId: Int {
        get { Int(id) }
        set { id = Int64(newValue) }
    }
}

extension LocationEntity {
    func toDomain() -> Location {
        Location(
            id: swiftId,
            name: name,
            type: type,
            dimension: dimension
        )
    }
}

extension Location {
    func toEntity(in context: NSManagedObjectContext) -> LocationEntity {
        let entity = LocationEntity(context: context)
        entity.id = Int64(id)
        entity.name = name
        entity.type = type
        entity.dimension = dimension
        return entity
    }
}

extension LocationEntity {
    func update(from location: Location) {
        self.name = location.name
        self.type = location.type
        self.dimension = location.dimension
    }
}
