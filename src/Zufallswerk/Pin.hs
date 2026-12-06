{-# LANGUAGE OverloadedLabels #-}
{-# LANGUAGE OverloadedStrings #-}
{-# LANGUAGE ScopedTypeVariables #-}

module Zufallswerk.Pin (zeigePinFenster) where

import Control.Exception (IOException, try)
import Control.Monad (forM_)
import Data.IORef (newIORef, readIORef, writeIORef)
import Data.List (intercalate)
import qualified Data.Text as T
import qualified GI.Gtk as Gtk

import Zufallswerk.Core (zufallsIndex)
import Zufallswerk.Language
import Zufallswerk.Password (kopiereZwischenablage)
import Zufallswerk.Settings (ladePinLaenge, speicherePinLaenge)

zeigePinFenster :: Gtk.Window -> Sprache -> IO ()
zeigePinFenster parent sprache = do
    window <- Gtk.new Gtk.Window
        [ (#title Gtk.:= T.pack (pinTitel sprache))
        , (#defaultWidth Gtk.:= 500)
        , (#defaultHeight Gtk.:= 650)
        , (#windowPosition Gtk.:= Gtk.WindowPositionCenterOnParent)
        ]
    Gtk.windowSetTransientFor window (Just parent)
    Gtk.windowSetModal window True

    box <- Gtk.new Gtk.Box
        [ (#orientation Gtk.:= Gtk.OrientationVertical)
        , (#spacing Gtk.:= 12)
        , (#marginStart Gtk.:= 26)
        , (#marginEnd Gtk.:= 26)
        , (#marginTop Gtk.:= 24)
        , (#marginBottom Gtk.:= 24)
        ]
    title <- Gtk.new Gtk.Label
        [ (#label Gtk.:= T.pack (pinTitel sprache))
        , (#halign Gtk.:= Gtk.AlignStart)
        ]
    description <- Gtk.new Gtk.Label
        [ (#label Gtk.:= T.pack (pinBeschreibung sprache))
        , (#halign Gtk.:= Gtk.AlignStart)
        ]
    lengthLabel <- Gtk.new Gtk.Label
        [ (#label Gtk.:= T.pack (pinLaenge sprache))
        , (#halign Gtk.:= Gtk.AlignStart)
        ]
    lengthSpin <- Gtk.spinButtonNewWithRange 4 12 1
    savedLength <- ladePinLaenge
    Gtk.spinButtonSetValue lengthSpin (fromIntegral savedLength)
    _ <- Gtk.on lengthSpin #valueChanged $ do
        value <- Gtk.spinButtonGetValueAsInt lengthSpin
        speicherePinLaenge (fromIntegral value)

    countLabel <- Gtk.new Gtk.Label
        [ (#label Gtk.:= T.pack (pinAnzahl sprache))
        , (#halign Gtk.:= Gtk.AlignStart)
        ]
    countSpin <- Gtk.spinButtonNewWithRange 1 10 1
    Gtk.spinButtonSetValue countSpin 5

    showCheck <- Gtk.new Gtk.CheckButton
        [ (#label Gtk.:= T.pack (pinAnzeigen sprache))
        , (#active Gtk.:= False)
        ]
    noRepeatCheck <- Gtk.new Gtk.CheckButton
        [ (#label Gtk.:= T.pack (pinKeineWiederholung sprache))
        , (#active Gtk.:= True)
        ]
    excludeCheck <- Gtk.new Gtk.CheckButton
        [ (#label Gtk.:= T.pack (pinZiffernAusschliessen sprache))
        , (#active Gtk.:= False)
        ]
    formatCheck <- Gtk.new Gtk.CheckButton
        [ (#label Gtk.:= T.pack (pinGruppieren sprache))
        , (#active Gtk.:= True)
        ]

    generateButton <- Gtk.new Gtk.Button
        [ (#label Gtk.:= T.pack (pinGenerieren sprache))
        ]
    resultsBox <- Gtk.new Gtk.Box
        [ (#orientation Gtk.:= Gtk.OrientationVertical)
        , (#spacing Gtk.:= 6)
        ]
    scroll <- Gtk.new Gtk.ScrolledWindow []
    Gtk.scrolledWindowSetPolicy scroll Gtk.PolicyTypeNever Gtk.PolicyTypeAutomatic
    Gtk.widgetSetSizeRequest scroll 0 220
    Gtk.containerAdd scroll resultsBox
    statusLabel <- Gtk.new Gtk.Label
        [ (#label Gtk.:= "")
        , (#halign Gtk.:= Gtk.AlignStart)
        , (#wrap Gtk.:= True)
        ]
    entropyLabel <- Gtk.new Gtk.Label
        [ (#label Gtk.:= "")
        , (#halign Gtk.:= Gtk.AlignStart)
        ]

    Gtk.boxPackStart box title False False 0
    Gtk.boxPackStart box description False False 0
    Gtk.boxPackStart box lengthLabel False False 0
    Gtk.boxPackStart box lengthSpin False False 0
    Gtk.boxPackStart box countLabel False False 0
    Gtk.boxPackStart box countSpin False False 0
    Gtk.boxPackStart box showCheck False False 0
    Gtk.boxPackStart box noRepeatCheck False False 0
    Gtk.boxPackStart box excludeCheck False False 0
    Gtk.boxPackStart box formatCheck False False 0
    Gtk.boxPackStart box generateButton False False 0
    Gtk.boxPackStart box scroll True True 0
    Gtk.boxPackStart box statusLabel False False 0
    Gtk.boxPackStart box entropyLabel False False 0

    generatedPins <- newIORef ([] :: [String])
    let updateRows = do
            pins <- readIORef generatedPins
            visible <- Gtk.toggleButtonGetActive showCheck
            formatted <- Gtk.toggleButtonGetActive formatCheck
            laenge <- Gtk.spinButtonGetValueAsInt lengthSpin
            alteZeilen <- Gtk.containerGetChildren resultsBox
            mapM_ (Gtk.containerRemove resultsBox) alteZeilen
            forM_ (zip [1 :: Int ..] pins) $ \(nummer, pin) -> do
                let displayPin = formatPin formatted (fromIntegral laenge) pin
                    sichtbarerPin = if visible then displayPin else map maskChar displayPin
                row <- Gtk.new Gtk.Box
                    [ (#orientation Gtk.:= Gtk.OrientationHorizontal)
                    , (#spacing Gtk.:= 12)
                    ]
                pinLabel <- Gtk.new Gtk.Label
                    [ (#label Gtk.:= T.pack (show nummer ++ ".  " ++ sichtbarerPin))
                    , (#halign Gtk.:= Gtk.AlignStart)
                    , (#hexpand Gtk.:= True)
                    , (#selectable Gtk.:= True)
                    ]
                copyButton <- Gtk.new Gtk.Button
                    [ (#label Gtk.:= T.pack (if sprache == Deutsch then "Kopieren" else "Copy"))
                    ]
                _ <- Gtk.on copyButton #clicked $ do
                    copied <- kopiereZwischenablage displayPin
                    Gtk.labelSetText statusLabel . T.pack $
                        either (const (clipboardFehler sprache))
                            (const (pinKopieren sprache (show nummer))) copied
                Gtk.boxPackStart row pinLabel True True 0
                Gtk.boxPackEnd row copyButton False False 0
                Gtk.containerAdd resultsBox row
            Gtk.widgetShowAll resultsBox

    _ <- Gtk.on showCheck #toggled updateRows
    _ <- Gtk.on formatCheck #toggled updateRows
    _ <- Gtk.on generateButton #clicked $ do
        laenge <- Gtk.spinButtonGetValueAsInt lengthSpin
        anzahl <- Gtk.spinButtonGetValueAsInt countSpin
        keineWiederholung <- Gtk.toggleButtonGetActive noRepeatCheck
        ziffernAusschliessen <- Gtk.toggleButtonGetActive excludeCheck
        let digits = if ziffernAusschliessen then "23456789" else "0123456789"
        pinsResult <- try (mapM
            (const (erzeugePin (fromIntegral laenge) digits keineWiederholung))
            [1 .. anzahl]) :: IO (Either IOException [String])
        case pinsResult of
            Left _ -> do
                Gtk.labelSetText statusLabel (T.pack (generierungsFehler sprache))
                Gtk.labelSetText entropyLabel ""
            Right pins -> do
                writeIORef generatedPins pins
                updateRows
                Gtk.labelSetText statusLabel ""
                let entropy = pinEntropyBits (fromIntegral laenge)
                        (length digits) keineWiederholung
                Gtk.labelSetText entropyLabel
                    (T.pack (pinEntropie sprache (round entropy)))

    closeButton <- Gtk.new Gtk.Button
        [ (#label Gtk.:= T.pack (pinSchliessen sprache))
        ]
    _ <- Gtk.on closeButton #clicked (Gtk.widgetDestroy window)
    Gtk.boxPackEnd box closeButton False False 0
    Gtk.containerAdd window box
    Gtk.widgetShowAll window

erzeugePin :: Int -> String -> Bool -> IO String
erzeugePin laenge digits keineWiederholung = go laenge Nothing
  where
    go 0 _ = pure ""
    go rest vorher = do
        let verfuegbar = case vorher of
                Just ziffer | keineWiederholung -> filter (/= ziffer) digits
                _ -> digits
        index <- zufallsIndex (length verfuegbar)
        let ziffer = verfuegbar !! index
        weitere <- go (rest - 1) (Just ziffer)
        pure (ziffer : weitere)

pinEntropyBits :: Int -> Int -> Bool -> Double
pinEntropyBits laenge digitCount keineWiederholung =
    logBase 2 (fromIntegral digitCount)
        + fromIntegral (laenge - 1)
            * logBase 2 (fromIntegral (digitCount - if keineWiederholung then 1 else 0))

formatPin :: Bool -> Int -> String -> String
formatPin True laenge pin | laenge > 4 = intercalate " " (chunksOf 4 pin)
formatPin _ _ pin = pin

chunksOf :: Int -> [a] -> [[a]]
chunksOf _ [] = []
chunksOf size xs = take size xs : chunksOf size (drop size xs)

maskChar :: Char -> Char
maskChar ' ' = ' '
maskChar _ = '•'
