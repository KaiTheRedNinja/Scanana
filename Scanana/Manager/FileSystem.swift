//
//  FileSystem.swift
//  Scanana
//
//  Created by Kai Quan Tay on 1/1/27.
//

import UIKit

enum FileSystem {
    static func read<T: Decodable>(relativePath: String, as _: T.Type) -> T? {
        let url = urlFor(relativePath: relativePath)
        do {
            let data = try Data(contentsOf: url)
            let decoded = try JSONDecoder().decode(T.self, from: data)

            return decoded
        } catch {
            print("Could not decode file at [\(url.path())]: \(error)")
            return nil
        }
    }

    static func write<T: Encodable>(relativePath: String, value: T) {
        let url = urlFor(relativePath: relativePath)
        guard let encoded = try? JSONEncoder().encode(value)
                else { return }
        do {
            try FileManager.default.createDirectory(at: url.deletingLastPathComponent(), withIntermediateDirectories: true)
            try encoded.write(to: url)
        } catch {
            print("Could not write file at [\(url.path())]: \(error)")
        }
    }

    static func exists(relativePath: String) -> Bool {
        let url = urlFor(relativePath: relativePath)
        return FileManager.default.fileExists(atPath: url.path())
    }

    static func delete(relativePath: String) {
        let url = urlFor(relativePath: relativePath)
        do {
            try FileManager.default.removeItem(at: url)
        } catch {
            print("Could not delete file at [\(url.path())]: \(error)")
        }
    }

    static func contentsOf(relativePath: String) -> [String]? {
        let url = urlFor(relativePath: relativePath)
        do {
            let contents = try FileManager.default.contentsOfDirectory(at: url, includingPropertiesForKeys: [.creationDateKey])
            let sorted = contents
                .compactMap { (child) -> (child: URL, date: Date)? in
                    guard let creationDate = try? child.resourceValues(forKeys: [.creationDateKey]).creationDate else { return nil }
                    return (child: child, date: creationDate)
                }
                .sorted {
                    $0.date < $1.date // earliest item first
                }
                .map { $0.child.lastPathComponent }

            return sorted
        } catch {
            print("Could not get contents of directory at [\(url.path())]: \(error)")
            return nil
        }
    }

    static func urlFor(relativePath: String) -> URL {
        docsDir().appending(path: relativePath)
    }

    static func docsDir() -> URL {
        let urls = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)
        return urls[0]
    }
}
