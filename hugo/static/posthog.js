(() => {
  const config = null;
  if (!config || location.origin !== "https://www.takeokunn.org") return;
  if (navigator.doNotTrack === "1" || navigator.globalPrivacyControl === true) return;
  const path = document.currentScript.dataset.article;
  if (!path?.startsWith("/posts/") || /[?#]/.test(path) || !crypto.randomUUID) return;
  fetch("https://" + config.region + ".i.posthog.com/i/v0/e/", {
    method: "POST",
    credentials: "omit",
    referrerPolicy: "no-referrer",
    redirect: "error",
    headers: { "Content-Type": "application/json" },
    body: JSON.stringify({
      api_key: config.token,
      event: "$pageview",
      distinct_id: crypto.randomUUID(),
      properties: {
        $host: location.hostname,
        $pathname: path,
        $process_person_profile: false
      }
    })
  }).catch(() => {});
})();
