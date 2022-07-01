# Fetcher

A lightweight REST API client written in Swift


## Overview

The framework exposes a tiny client and a few helper protocols to consume REST APIs.

The core of the framework is the `Fetcher` API client itself along with the `APIURL` protocol. 
These two are connected in a way that the `Fetcher` only operates on implementations of `APIURL`.
The main reason for operating with `Fetcher/APIURL` is to avoid having hardcoded URL strings accross your entire 
codebase. Instead, you can wrap them in enums that conform to the `APIURL` protocol.

Of course `Fetcher` can also operate on plain `URLRequest` objects to fetch the response data, if needed.
