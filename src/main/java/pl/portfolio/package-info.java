/**
 * Główny pakiet aplikacji app_portfolio.
 *
 * <p>Każdy moduł domenowy ({@code identity}, {@code catalog}, {@code relations},
 * {@code datadict}, {@code sbom}, {@code vuln}, {@code policy}, {@code alerting},
 * {@code reporting}) oraz wspólny moduł {@code common} ma wewnętrzny podział:
 * <ul>
 *   <li>{@code api} — kontrolery Spring MVC i rekordy DTO;</li>
 *   <li>{@code domain} — serwisy, modele domenowe i porty;</li>
 *   <li>{@code infra} — repozytoria i dokumenty MongoDB, klienci HTTP, schedulery.</li>
 * </ul>
 * Zależności między modułami domenowymi przechodzą wyłącznie przez warstwę {@code domain}.
 */
package pl.portfolio;
