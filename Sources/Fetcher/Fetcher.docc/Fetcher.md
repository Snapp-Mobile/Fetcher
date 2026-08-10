# ``Fetcher``

@Metadata {
    @PageImage(purpose: icon, source:"Fetcher-logo")
}

A lightweight, modern, and robust REST API client written in Swift.

## Overview

`Fetcher` is a Swift package designed to simplify interactions with RESTful APIs. It provides a clean, protocol-oriented, and testable solution for making network requests, handling responses, and managing common API workflows like authentication and error handling.

The core of the framework is the ``Fetcher/Fetcher`` struct, which acts as the main client for performing requests. It operates on objects conforming to the ``Fetcher/APIURL`` protocol, which provides a structured and type-safe way to define your API endpoints, avoiding scattered URL strings across your codebase.

Key features include:
- **Asynchronous API**: Modern `async/await` syntax for clean and concurrent network calls (``Fetcher/Fetcher/perform(_:)``).
- **Protocol-Driven Endpoints**: Define your API endpoints semantically using the ``Fetcher/APIURL`` protocol.
- **Robust Error Handling**: A comprehensive ``Fetcher/APIError`` enum to represent various network and server errors.
- **Token Management**: Built-in logic to handle token-based authentication, including automatic retries and token refresh (``Fetcher/Fetcher/fetch(_:token:allowRetry:)``).
- **Environment-Based Configuration**: Use the ``Fetcher/FetcherEnvironment`` protocol to inject dependencies like `URLSession` and custom logic, making your networking layer highly testable.
- **Concurrency Utilities**: Helpers for running multiple requests in parallel (e.g., ``Fetcher/Fetcher/fetchBoth(_:_:)``).

Whether you're fetching data for a simple request or building a complex multi-endpoint workflow, `Fetcher` provides the tools to do so cleanly and efficiently.

## Topics

### API Client
- ``Fetcher/Fetcher``

### Protocols
- ``Fetcher/APIURL``
- ``Fetcher/FetcherEnvironment``

### Models
- ``Fetcher/Token``

### Error Handling
- ``Fetcher/APIError``
