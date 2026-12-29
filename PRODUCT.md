<!--
SPDX-FileCopyrightText: Copyright Logically Magic Inc. <hello@logicallymagic.com>
SPDX-FileCopyrightText: Copyright Hamid Jahanzad <Hamid@Jahanzad.com>
SPDX-FileCopyrightText: Copyright Contributors to the Lend8:Admin
SPDX-License-Identifier: Apache-2.0
-->

# Lend8:Admin - the Lend8 operator console: a staff-only SDUI rendering host over the admin pages each service publishes.

The Lend8 operator console: a staff-only SDUI rendering host over the admin pages each service publishes.

## Use cases

- An operator signs in and browses the page tree of every Lend8 service.
- A page is defined by the owning service and painted through `Sentin8SduiPage`; the console carries no page definition.
- The sidebar carries the tenant brand and the signed-in operator menu.

## Full documentation

See [README.md](README.md), [DESIGN.md](DESIGN.md) and [BUSINESS.md](BUSINESS.md).
