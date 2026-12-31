/** OH-02: the same terms as in the app, version 1.1 (see lib/account.ts). */
const TERMS = [
  ["What AgriVision AI does", "It suggests a likely disease from a leaf photo. It gives decision support and does not replace an expert."],
  ["Your photos", "A photo that you check on this website is not saved. In the app, the server keeps a photo only if you have an account and allow sharing there. Location and other hidden details are removed from every photo."],
  ["Your account", "An account is optional. If you create one, we store your name, your phone number or email, your language, your results, and your district and crops if you add them. You can delete everything in your profile in the app."],
  ["Treatment advice", "Always read the product label and follow the safety steps before spraying."],
];

export function TermsBox() {
  return (
    <>
      <details className="terms">
        <summary>Read the terms and privacy policy</summary>
        <dl>
          {TERMS.map(([title, text]) => <div key={title}><dt>{title}</dt><dd>{text}</dd></div>)}
        </dl>
      </details>
      <label className="check">
        <input type="checkbox" required />
        I accept the terms of use and privacy policy
      </label>
    </>
  );
}
