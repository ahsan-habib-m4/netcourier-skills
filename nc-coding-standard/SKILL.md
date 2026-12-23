---
name: nc-coding-standard
description: The NetCourier new-stack coding standard - package layout, naming, controllers, DTO records, MapStruct mappers, services in netcourier-ng, validators, ApiResponse, logging and the metafour-ui-v2 screen rules. Use when writing, moving or reviewing Java or screen code in netcourier-data (v2), netcourier-online (portal), netcourier-ng or a supplier integration, and when asked to "follow our convention / coding standard / new controller". Not for legacy screens being left as they are, mafv2 (React) or netcourier-rs internals.
---

# NetCourier coding standard (new stack)

No written standard exists in the repos: this file is taken from the current new code. Reference classes:
- **BO v2:** `netcourier-data` `v2/controller/CountryController`
- **CP portal:** `netcourier-online` `portal/controller/AddressManagerController` and `ContactController`
- **Service:** `netcourier-ng` `AddressExportService` / `AddressExportServiceImpl`
- **Validator:** `CountryValidatorNg`

When in doubt, open the nearest of these and copy its pattern. Do not follow `netcourier-docs`.

## 1. Where code goes
| Layer | Location |
|---|---|
| BO v2 controller | `netcourier-data` `…data.v2.controller`, bean name `v2<Name>Controller`, mapped under `/v2/<area>/<screen>` |
| CP controller | `netcourier-online` `…online.portal.controller`, bean name `portal<Name>Controller`, mapped under `/portal/<screen>` |
| DTO / mapper used by one app | that app's `v2/dto`, `v2/mapper` or `portal/dto`, `portal/mapper` |
| DTO / mapper shared by apps | `netcourier-ng-api-provider` `ng.service.dto` / `ng.service.mapper` |
| Service interface | `netcourier-ng-api` `ng.service.<Name>Service` |
| Service implementation | `netcourier-ng-api-impl` `ng.service.impl.<Name>ServiceImpl` |
| Validator | `netcourier-ng-api-impl` `ng.validator.<Name>ValidatorNg` |
| Supplier integration | `CP Redevelopment_ Integration Rewriting Guide.docx`: DTO + Mapper in the integration package, `getIntegrationView` / `toIntegrationData`, HTML named after the bean |

Business logic goes in the service, not the controller. A new screen gets a new controller: never extend or reuse the old controller (old screens stay untouched).

## 2. Naming
- **Classes:** `<Name>Controller`, `<Name>Service` + `<Name>ServiceImpl`, `<Name>Mapper`, `<Name>Dto`, `<Name>ValidatorNg`. In new code use `Dto` (not `DTO` or `View`). Leave existing names as they are.
- **Methods:** verbs that say what they do (`showCountry`, `saveCountry`, `archiveCountry`, `exportAddresses`). Mapper methods are `toDto`, `toEntity` and `updateEntity`.
- **Constants:** `private static final` in UPPER_SNAKE for page paths (`COUNTRY_PAGE = "v2/geography/country"`), model keys, message keys and magic values. No repeated string literals (Sonar).
- Package-private or private by default. `public` only for request handlers and real API.

## 3. Controllers
- `@Slf4j @RequiredArgsConstructor @Controller("v2XxxController") @RequestMapping(...)`, extending the app's `AbstractNetController`. Dependencies are `private final` fields (constructor injection). No `@Autowired` fields in new code.
- Use `@GetMapping` / `@PostMapping`, not `@RequestMapping(method=…)`.
- Page handlers return the page constant and put **DTOs, never entities,** in the model.
- AJAX handlers: `@ResponseBody ResponseEntity<ApiResponse<…>>`:
  - `ApiResponse.success(message, …)`.
  - `ResponseEntity.badRequest().body(ApiResponse.fail(i18nMessageService.get(VALIDATION_FAILED), errors))`, with `errors` from `i18nMessageService.getValidationMessages(bindingResult)`.
  - The shared v2 JS (`v2/common/js/common.js`) reads `fieldErrors`, `reloads` and `redirectTo`, so keep that shape.
- Save flow, as in `saveCountry`:
  1. Load the entity, or build a new one.
  2. `mapper.updateEntity(dto, entity)`.
  3. Run the validator (`xxxValidator.validate(entity, bindingResult, validator)`).
  4. Return 400 on errors.
  5. Call the service.
  6. Return `ApiResponse.success`.
- Check the input before you use it: blank or unknown ids return 400 or 404 with a message key. Validate request filters with a service check, as `isValidAddressManagerFilterParam` does.
- Logging: parameterised `log.info("… '{}'", sanitizeForLog(value))` for user input. `log.error("…", id, e)` with the exception and context. No `printStackTrace` and no `System.out`.
- File downloads stream through the service to `response.getOutputStream()` and set the content type, UTF-8 and `Content-Disposition`. `sendError` only if `!response.isCommitted()`.

## 4. DTOs, mappers, validators
- **DTOs** are Java `record`s with Jakarta / Metafour constraints and message keys: `@NotNull(message = "{…}")`, `@Text(maxlength = …)`, `@Pattern`. Dates are `LocalDate` / `LocalTime` (format them in Thymeleaf with `#temporals.format`). Key-value options use `DataOption`.
- **Mappers** are MapStruct interfaces, `@Mapper(componentModel = MappingConstants.ComponentModel.SPRING, unmappedTargetPolicy = ReportingPolicy.IGNORE)`. In `updateEntity`, `@Mapping(target = "…", ignore = true)` the id, status, version and relations. Use `@BeanMapping(ignoreByDefault = true)` for partial updates such as a profile form.
- **Validators** are `@Component` classes with `validate(entity, Errors, Validator)`. They run the bean constraints first and return on errors, then do business checks with `errors.rejectValue(field, messageKey)`. Extend the existing validator for that entity rather than adding a new class.

## 5. Services
- An interface in `netcourier-ng-api` with Javadoc on each method (purpose, parameters, what is closed or returned), and a `@Service @RequiredArgsConstructor @Slf4j` implementation.
- Large reads and exports are batched (`BATCH_SIZE = 1000`, loop until a short page). Use try-with-resources for streams.
- `@Transactional` on service methods that write several rows. Never in controllers.
- Reuse an existing service method before adding one, and look in netcourier-ng first.

## 6. General Java
- Java 21 / Spring Boot 3 (`jakarta.*`). Use `var` in local loops, `Optional`/streams where they read clearly, `.toList()`, and `StringUtils.isBlank` / `isNotBlank` (static imports).
- Imports are grouped (static first, then `java`, `org`, `com`, `jakarta`/`lombok`) and sorted within each group. No wildcards and no unused imports.
- Tabs for indentation, as in the existing files. Keep lines readable (about 120 characters) and methods short. Extract private helpers rather than nest deeply.
- Comments: a class Javadoc on new classes, and short comments only where the reason isn't obvious. No commented-out code.
- No SQL string building from user input. Use bind parameters. Quoted id lists must come from trusted ids only.
- Every user-visible text is a message key in en, de and ar.
- Watch for what SonarQube flags: duplicated literals, unused fields and constants, empty catch blocks, raw types, high cognitive complexity, and a missing `final` on injected fields.

## 7. Screens (metafour-ui-v2)
Follow the `nc-ui-screen` skill: v2 page and fragment locations, the theme first and screen CSS last, the table and button classes, `showToast`, `LoadingOverlay`, CSRF, `__${release_version}__` and the action icons (`mdi-pencil-outline` / `mdi-trash-can-outline`). Screen JS for BO lives in `resources/v2/<area>/js/<screen>.js` and posts with the shared `common.js` handlers.

## Before finishing
- Compare your diff with the reference class for the same layer: package, names, annotations, response shape and import order.
- Compile the changed modules. If netcourier-ng changed, build it before the app that uses it, and report the build order.
- Leave changes uncommitted. Report files per repo, and note any place where you deviated from this standard, and why.
