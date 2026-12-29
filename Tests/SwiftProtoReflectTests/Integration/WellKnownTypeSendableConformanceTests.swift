//
// WellKnownTypeSendableConformanceTests.swift
// SwiftProtoReflectTests
//
// Created: 2026-12-29
//

import Foundation
import XCTest

@testable import SwiftProtoReflect

/// Verifies that well-known type value objects, handlers and handler metatypes are `Sendable`.
///
/// Each test is a compile-time guarantee — the file won't build unless the conformance holds.
/// Without these conformances the values cannot cross the `WellKnownTypesRegistry` actor boundary
/// in the Swift 6 language mode.
final class WellKnownTypeSendableConformanceTests: XCTestCase {

  private func requireSendable<T: Sendable>(_ type: T.Type) {}

  // MARK: - Value objects

  func test_timestampValue_conformsSendable() {
    requireSendable(TimestampHandler.TimestampValue.self)
  }

  func test_durationValue_conformsSendable() {
    requireSendable(DurationHandler.DurationValue.self)
  }

  func test_emptyValue_conformsSendable() {
    requireSendable(EmptyHandler.EmptyValue.self)
  }

  func test_fieldMaskValue_conformsSendable() {
    requireSendable(FieldMaskHandler.FieldMaskValue.self)
  }

  func test_structValue_conformsSendable() {
    requireSendable(StructHandler.StructValue.self)
  }

  func test_valueValue_conformsSendable() {
    requireSendable(ValueHandler.ValueValue.self)
  }

  func test_anyValue_conformsSendable() {
    requireSendable(AnyHandler.AnyValue.self)
  }

  // MARK: - Handlers

  func test_builtInHandlers_conformSendable() {
    requireSendable(TimestampHandler.self)
    requireSendable(DurationHandler.self)
    requireSendable(EmptyHandler.self)
    requireSendable(FieldMaskHandler.self)
    requireSendable(StructHandler.self)
    requireSendable(ValueHandler.self)
    requireSendable(ListValueHandler.self)
    requireSendable(AnyHandler.self)
    requireSendable(StringValueHandler.self)
    requireSendable(Int32ValueHandler.self)
    requireSendable(Int64ValueHandler.self)
    requireSendable(UInt32ValueHandler.self)
    requireSendable(UInt64ValueHandler.self)
    requireSendable(BoolValueHandler.self)
    requireSendable(FloatValueHandler.self)
    requireSendable(DoubleValueHandler.self)
    requireSendable(BytesValueHandler.self)
  }

  func test_handlerMetatype_conformsSendable() {
    let handler: any WellKnownTypeHandler.Type = TimestampHandler.self
    let _: any Sendable = handler
  }

  // MARK: - Actor boundary

  func test_getHandler_whenCalledFromOutsideActor_returnsHandlerMetatype() async {
    let registry = WellKnownTypesRegistry()

    let handler = await registry.getHandler(for: WellKnownTypeNames.timestamp)

    XCTAssertTrue(handler is TimestampHandler.Type)
  }

  func test_createSpecialized_whenCalledFromOutsideActor_returnsSpecializedValue() async throws {
    let registry = WellKnownTypesRegistry()
    let original = try TimestampHandler.TimestampValue(seconds: 42, nanos: 7)
    let message = try await registry.createDynamic(from: original, typeName: WellKnownTypeNames.timestamp)

    let specialized = try await registry.createSpecialized(from: message, typeName: WellKnownTypeNames.timestamp)

    XCTAssertEqual(specialized as? TimestampHandler.TimestampValue, original)
  }
}
