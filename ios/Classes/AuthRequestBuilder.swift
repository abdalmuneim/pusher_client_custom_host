//
//  AuthRequestBuilder.swift
//  pusher_client
//
//  Created by Romario Chinloy on 10/27/20.
//

import Foundation
import PusherSwiftWithEncryption

class AuthRequestBuilder: AuthRequestBuilderProtocol {
    private let lock = NSLock()
    private var _pusherAuth: PusherAuth

    /// Replaced on a later `init` (e.g. a new bearer token after the user
    /// signs in again), and read when a channel is authorized, possibly
    /// from another thread.
    var pusherAuth: PusherAuth {
        get {
            lock.lock()
            defer { lock.unlock() }
            return _pusherAuth
        }
        set {
            lock.lock()
            _pusherAuth = newValue
            lock.unlock()
        }
    }

    init(pusherAuth: PusherAuth) {
        self._pusherAuth = pusherAuth
    }

    func requestFor(socketID: String, channelName: String) -> URLRequest? {
        let pusherAuth = self.pusherAuth
        var request = URLRequest(url: URL(string: pusherAuth.endpoint)!)
        request.httpMethod = "POST"
        do {
            let authRequest = AuthRequest(socket_id: socketID, channel_name: channelName)
            if(pusherAuth.headers.values.contains("application/json")) {
                request.httpBody = try JSONEncoder().encode(authRequest)
            } else {
                request.httpBody = authRequest.valueUrlEncoded!.data(using: String.Encoding.utf8)
            }

            pusherAuth.headers.forEach { (key: String, value: String) in
                request.addValue(value, forHTTPHeaderField: key)
            }

            return request
        } catch {
            return nil
        }
    }
}
