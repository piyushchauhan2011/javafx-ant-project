package com.example;

import javafx.application.Application;
import javafx.scene.Scene;
import javafx.scene.control.ScrollPane;
import javafx.scene.image.Image;
import javafx.scene.image.ImageView;
import javafx.stage.Stage;

public class MapViewer extends Application {
    public void start(Stage primaryStage) {
        var mapDir = getClass().getResource("/map/");
        if (mapDir == null) {
            throw new IllegalStateException(
                    "Missing classpath folder /map/ (copy src/map into build output).");
        }
        String mapImageBase = mapDir.toExternalForm();

        Image img = new Image(mapImageBase + "map.jpg");
        ImageView imgView = new ImageView(img);

        ScrollPane root = new ScrollPane(imgView);
        Scene scene = new Scene(root, 600, 400);

        primaryStage.setTitle("Map Viewer");
        primaryStage.setScene(scene);
        primaryStage.show();
    }

    public static void main(String[] args) {
        launch(args);
    }
}
