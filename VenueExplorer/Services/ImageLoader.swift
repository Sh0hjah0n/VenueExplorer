//
//  ImageLoader.swift
//  VenueExplorer
//
//  Image loading abstraction with built-in in-memory caching.
//  Returns a `Cancellable` so that callers (cells in particular) can
//  stop a download as soon as they are about to be reused.
//

import UIKit

protocol Cancellable: AnyObject {
    func cancel()
}

protocol ImageLoader: AnyObject {
    @discardableResult
    func loadImage(from url: URL,
                   completion: @escaping (UIImage?) -> Void) -> Cancellable
}

final class RemoteImageLoader: ImageLoader {

    private let session: URLSession
    private let cache: NSCache<NSURL, UIImage>
    private let callbackQueue: DispatchQueue

    init(session: URLSession = .shared,
         cache: NSCache<NSURL, UIImage> = NSCache(),
         callbackQueue: DispatchQueue = .main) {
        self.session = session
        self.cache = cache
        self.callbackQueue = callbackQueue
    }

    @discardableResult
    func loadImage(from url: URL,
                   completion: @escaping (UIImage?) -> Void) -> Cancellable {
        if let cached = cache.object(forKey: url as NSURL) {
            callbackQueue.async { completion(cached) }
            return NoOpCancellable()
        }

        let task = session.dataTask(with: url) { [cache, callbackQueue] data, _, error in
            let image: UIImage? = {
                guard error == nil, let data = data else { return nil }
                return UIImage(data: data)
            }()

            if let image = image {
                cache.setObject(image, forKey: url as NSURL)
            }
            callbackQueue.async { completion(image) }
        }
        task.resume()
        return URLSessionTaskCancellable(task: task)
    }
}

// MARK: - Cancellable Adapters

private final class URLSessionTaskCancellable: Cancellable {

    private let task: URLSessionTask

    init(task: URLSessionTask) { self.task = task }

    func cancel() { task.cancel() }
}

private final class NoOpCancellable: Cancellable {
    func cancel() {}
}
