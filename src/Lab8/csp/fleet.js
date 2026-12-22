// REST-клієнт: усі зміни йдуть через fetch до /fleet/api/drivers
const API = "/fleet/api/drivers";

async function call(method, path, body) {
  const res = await fetch(API + path, {
    method,
    headers: { "Content-Type": "application/json; charset=utf-8" },
    body: body && JSON.stringify(body),
  });
  const text = await res.text();
  const data = text ? JSON.parse(text) : null;
  if (!res.ok) throw new Error(data?.error || "HTTP " + res.status);
  return data;
}

function showError(err) {
  const p = document.getElementById("error");
  p.textContent = err.message;
  p.hidden = false;
}

function goToList(done, id) {
  location.href = `drivers.csp?via=rest&done=${done}&id=${encodeURIComponent(id)}`;
}

async function removeDriver(id) {
  if (!confirm("Видалити водія?")) return;
  try {
    await call("DELETE", "/" + encodeURIComponent(id));
    goToList("delete", id);
  } catch (err) { showError(err); }
}

const form = document.getElementById("driver");
if (form && form.dataset.via === "rest") {
  const f = form.elements;
  const id = f.OBJID.value;

  if (id) {
    call("GET", "/" + encodeURIComponent(id)).then(d => {
      f.FullName.value = d.FullName ?? "";
      f.LicenseNumber.value = d.LicenseNumber ?? "";
      f.BirthDate.value = d.BirthDate ?? "";
      f.LicenseCategories.value = (d.LicenseCategories ?? []).join(", ");
      f.MentorId.value = d.MentorId ?? "";
    }).catch(showError);
  }

  form.addEventListener("submit", async e => {
    e.preventDefault();
    const driver = {
      FullName: f.FullName.value,
      LicenseNumber: f.LicenseNumber.value,
      LicenseCategories: f.LicenseCategories.value.split(",").map(s => s.trim()).filter(Boolean),
    };
    // порожні поля не надсилаємо, для сервісу це "немає значення"
    if (f.BirthDate.value) driver.BirthDate = f.BirthDate.value;
    if (f.MentorId.value) driver.MentorId = Number(f.MentorId.value);
    try {
      const saved = id ? await call("PUT", "/" + encodeURIComponent(id), driver) : await call("POST", "", driver);
      goToList(id ? "update" : "create", saved.Id);
    } catch (err) { showError(err); }
  });
}
