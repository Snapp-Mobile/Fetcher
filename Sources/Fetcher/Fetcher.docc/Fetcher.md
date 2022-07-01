# ``Fetcher``

A lightweight REST API client written in Swift

## Overview

The framework exposes a tiny client and a few helper protocols to consume REST APIs.

The core of the framework is the ``Fetcher/Fetcher`` API client itself along with the ``Fetcher/APIURL`` protocol. 
These two are connected in a way that the ``Fetcher/Fetcher`` only operates on implementations of ``Fetcher/APIURL``.
The main reason for operating with ``Fetcher/APIURL`` is to avoid having hardcoded URL strings accross your entire 
codebase. Instead, you can wrap them in enums that conform to the ``Fetcher/APIURL`` protocol.

Of course ``Fetcher/Fetcher`` can also operate on plain `URLRequest` objects to fetch the response data, if needed.

## Topics

### <!--@START_MENU_TOKEN@-->Group<!--@END_MENU_TOKEN@-->

- <!--@START_MENU_TOKEN@-->``Symbol``<!--@END_MENU_TOKEN@-->
