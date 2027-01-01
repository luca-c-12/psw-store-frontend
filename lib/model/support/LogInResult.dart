enum LogInResult {
  logged,
  error_unknown,         // dettagli in Model.ultimoErroreLogin
  account_disattivato,   // credenziali giuste, ma l'account è disattivato: si chiede se riattivarlo
}
