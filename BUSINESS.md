<!--
SPDX-FileCopyrightText: Copyright Logically Magic Inc. <hello@logicallymagic.com>
SPDX-FileCopyrightText: Copyright Hamid Jahanzad <Hamid@Jahanzad.com>
SPDX-FileCopyrightText: Copyright Contributors to the Lend8:Admin
SPDX-License-Identifier: Apache-2.0
-->

# Lend8:Admin - Business Requirements & Functionality

> Audience: product owners and business analysts. See [architecture](README.md)
> and [detailed design](DESIGN.md).

## 1. Business Purpose

The Lend8 operator console: a staff-only SDUI rendering host over the admin pages each service publishes.

## 2. Business Scope

- An operator signs in and browses the page tree of every Lend8 service.
- A page is defined by the owning service and painted through `Sentin8SduiPage`; the console carries no page definition.
- The sidebar carries the tenant brand and the signed-in operator menu.

## 3. Business Rules & Invariants

- The app never calls a backend directly; every call goes through the BFF proxy.
- The app holds no access token.
- Every page isolates to the tenant in the runtime context.

## 4. Target-User Roles & Use Cases

| Role | Use case |
|---|---|
| Operator | Uses the console pages |
| Marketplace user | Uses the product surfaces |

## 5. Dependencies & Reliance on Other Services

| Dependency | Purpose |
|---|---|
| Sentin8:BFF | Proxy, session custody, token attach |
| Sentin8:Auth | Sign-in |
| Lend8 services | Data and SDUI pages |

## 6. Acceptance Criteria

- A signed-in user can open every page and read its data through the BFF.
- A failed request shows the service message rather than a blank panel.
- Every page isolates to the tenant in the runtime context.
