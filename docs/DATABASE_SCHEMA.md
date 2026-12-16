# Database schema (planned, Phase 4, Drift/SQLite)

## Columns on every content table
`id, text_sa, text_te, text_en, text_hi, source_id→ContentSource, chapter, verse, translator,
research_status(draft|under_research|reviewed|verified|published), verified_on, verified_by,
license_id→ContentLicense, access_class(A–E), updated_at`

## Sources and verification
- ContentSource(id, title, edition, editor, year, kind: manuscript|critical_edition|printed|oral, extent: complete|partial|lost|unavailable, url)
- ContentLicense(id, holder, terms, permission_proof)
- ResearchVerification(id, entity, entity_id, status, reviewer, date, note)

## Deities
- Bhairava(id, slug, classification: ashta|sixty_four|mahakala|kala|batuka|svacchanda|other)
- BhairavaTradition(id, name, region, source_id)
- ImageTradition(id, bhairava_id, tradition_id, complexion, faces, arms, weapons, mudras, vahana, shakti, direction)
  – one row per tradition; variants are never merged.
- BhairavaImage(id, bhairava_id, image_tradition_id, size_kind, path, artist, license_id, approval)

## Library
TantraText, TantraChapter(text_id), ScriptureVerse(chapter_id), Mantra(deity_id, initiation_required),
Stotra, Yantra(is_reconstruction), Dharana(number 1–112, verse_id)

## Practice
SadhanaLevel(1–6), Sadhana(level_id), UgraSadhana(sadhana_id), SadhanaClassification, InitiationRequirement,
SadhanaSafetyGuideline, SadhanaResearchReference

## Places and calendar
Temple(verified flags per field), TempleFestival, PanchangEvent, Remedy, AudioTrack(license_id)

## User (device only)
UserBookmark, JapaHistory, UserNotes, AppSettings

## Guru (server only, never on the device)
GuruProfile, GuruLineage, GuruAuthorization, RestrictedContentPermission, AuthorizationAuditLog (append-only)
