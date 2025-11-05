//
//  CharacterEntity.swift
//  RickAndMortyApp
//
//  Created by ymayma on 03.11.2025.
//

import Foundation
import CoreData

@objc(CharacterEntity)
public final class CharacterEntity: NSManagedObject {}

extension CharacterEntity: Identifiable {}

extension CharacterEntity {
    @nonobjc public class func fetchRequest() -> NSFetchRequest<CharacterEntity> {
        NSFetchRequest<CharacterEntity>(entityName: "CharacterEntity")
    }
}

extension CharacterEntity {
    @NSManaged public var id: Int64
    @NSManaged public var name: String
    @NSManaged public var status: String
    @NSManaged public var species: String
    @NSManaged public var gender: String
    @NSManaged public var imageURL: String?
    @NSManaged public var originURL: String?
    @NSManaged public var locationURL: String?
    @NSManaged public var originId: Int64
    @NSManaged public var locationId: Int64
}

extension CharacterEntity {
    var swiftId: Int {
        get { Int(id) }
        set { id = Int64(newValue) }
    }
    
    var swiftOriginId: Int? {
        get { originId > 0 ? Int(originId) : nil }
        set { originId = Int64(newValue ?? 0) }
    }
    
    var swiftLocationId: Int? {
        get { locationId > 0 ? Int(locationId) : nil }
        set { locationId = Int64(newValue ?? 0) }
    }
}

extension CharacterEntity {
    func toDomain() -> Character {
        Character(
            id: swiftId,
            name: name,
            status: status,
            species: species,
            gender: gender,
            imageURL: imageURL.flatMap(URL.init),
            originURL: originURL.flatMap(URL.init),
            locationURL: locationURL.flatMap(URL.init),
            originId: swiftOriginId,
            locationId: swiftLocationId
        )
    }
}

extension Character {
    func toEntity(in context: NSManagedObjectContext) -> CharacterEntity {
        let entity = CharacterEntity(context: context)
        entity.id = Int64(id)
        entity.name = name
        entity.status = status
        entity.species = species
        entity.gender = gender
        entity.imageURL = imageURL?.absoluteString
        entity.originURL = originURL?.absoluteString
        entity.locationURL = locationURL?.absoluteString
        entity.originId = Int64(originId ?? 0)
        entity.locationId = Int64(locationId ?? 0)
        return entity
    }
}

extension CharacterEntity {
    func update(from character: Character) {
        self.name = character.name
        self.status = character.status
        self.species = character.species
        self.gender = character.gender
        self.imageURL = character.imageURL?.absoluteString
        self.originURL = character.originURL?.absoluteString
        self.locationURL = character.locationURL?.absoluteString
        self.originId = Int64(character.originId ?? 0)
        self.locationId = Int64(character.locationId ?? 0)
    }
}
