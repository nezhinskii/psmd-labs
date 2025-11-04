//
//  CoreDataManager.swift
//  RickAndMortyApp
//
//  Created by ymayma on 03.11.2025.
//

import CoreData

final class CoreDataManager {
    static let shared = CoreDataManager()
    
    private let container: NSPersistentContainer
    
    private init() {
        container = NSPersistentContainer(name: "RickAndMortyApp")
        container.loadPersistentStores { _, error in
            if let error = error {
                print("CoreData error: \(error)")
            }
        }
        container.viewContext.mergePolicy = NSMergeByPropertyObjectTrumpMergePolicy
    }
    
    var context: NSManagedObjectContext {
        container.viewContext
    }
    
    private var backgroundContext: NSManagedObjectContext {
        container.newBackgroundContext()
    }
    
    func save(characters: [Character], page: Int, nextURL: URL?) async {
        let context = backgroundContext
        
        await context.perform{
            let pageFetch: NSFetchRequest<PageEntity> = PageEntity.fetchRequest()
            pageFetch.predicate = NSPredicate(format: "page == %d", Int64(page))
            if let oldPage = try? context.fetch(pageFetch).first {
                context.delete(oldPage)
            }
            
            let characterIds = characters.map { $0.id }
            for character in characters {
                _ = character.toEntity(in: context) // upsert по id
            }
            
            let pageEntity = PageEntity(context: context)
            pageEntity.page = Int64(page)
            pageEntity.characterIdsArray = characterIds
            pageEntity.nextURL = nextURL?.absoluteString
            
            do {
                try context.save()
            } catch {
                print("Save error: \(error)")
            }
        }
    }
    
    func getPage(_ page: Int) -> CharacterPage? {
        let context = self.context
        
        let pageFetch: NSFetchRequest<PageEntity> = PageEntity.fetchRequest()
        pageFetch.predicate = NSPredicate(format: "page == %d", Int64(page))
        
        guard
            let pageEntity = try? context.fetch(pageFetch).first,
            let data = pageEntity.characterIds,
            let ids = try? JSONDecoder().decode([Int].self, from: data)
        else { return nil }
        
        let charFetch: NSFetchRequest<CharacterEntity> = CharacterEntity.fetchRequest()
        charFetch.predicate = NSPredicate(format: "id IN %@", ids)
        charFetch.sortDescriptors = [NSSortDescriptor(key: "id", ascending: true)]
        
        guard let entities = try? context.fetch(charFetch) else { return nil }
        
        let characters = entities.map { $0.toDomain() }
        let nextURL = pageEntity.nextURL.flatMap(URL.init)
        
        return CharacterPage(characters: characters, nextPageURL: nextURL)
    }
}
