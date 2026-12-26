package fr.david.raccourcijw;

import android.app.Activity;
import android.content.ActivityNotFoundException;
import android.content.Intent;
import android.net.Uri;
import android.os.Bundle;
import android.widget.Toast;

/** Ouvre la page des vidéos de jw.org dans BrowseHere, puis se ferme. */
public class OpenActivity extends Activity {
    private static final String URL = "https://www.jw.org/fr/biblioth%C3%A8que/videos/";

    @Override protected void onCreate(Bundle state) {
        super.onCreate(state);
        Intent i = new Intent(Intent.ACTION_VIEW, Uri.parse(URL)).addFlags(Intent.FLAG_ACTIVITY_NEW_TASK);
        try {
            startActivity(i.setPackage("com.tcl.browser"));
        } catch (ActivityNotFoundException e) {
            Toast.makeText(this, "Installez le navigateur BrowseHere pour ouvrir jw.org", Toast.LENGTH_LONG).show();
        }
        finish();
    }
}
