let selectedCountry = 'РФ (Элком)';

const countryBadges = document.querySelectorAll('.country-badge');
countryBadges.forEach(badge => {
    badge.addEventListener('click', () => {
        countryBadges.forEach(b => b.classList.remove('active-country'));
        badge.classList.add('active-country');
        selectedCountry = badge.textContent.trim();
    });
});

async function sendText(event) {
      event.preventDefault();
      const form = document.getElementById("textForm");
      const formData = new FormData(form);

      formData.append('selected_country', selectedCountry);

      const response = await fetch("/", {
        method: "POST",
        body: formData
      });

      const data = await response.json();
      const resultDiv = document.getElementById("result");
      resultDiv.innerHTML = `
        <p class="information_text_download">Файл подписи <br>сгенерирован</p>
        <a href="${data.html_url}" download>
      <button type="button">Скачать</button>
    </a>`;
    }