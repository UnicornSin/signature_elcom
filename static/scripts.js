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

    const generateButton = form.querySelector("button[type='submit']");

    const downloadLink = document.createElement("a");
    downloadLink.href = data.html_url;
    downloadLink.download = "";

    const downloadButton = document.createElement("button");
    downloadButton.type = "button";
    downloadButton.textContent = "Скачать";

    downloadLink.appendChild(downloadButton);
    generateButton.replaceWith(downloadLink);


    const resultDiv = document.getElementById("result");
    resultDiv.innerHTML = `
        <p class="information_text_download">Файл подписи <br>сгенерирован</p>`;
}