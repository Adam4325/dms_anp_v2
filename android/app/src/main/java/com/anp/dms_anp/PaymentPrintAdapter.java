package com.anp.dms_anp;

import android.os.Bundle;
import android.os.CancellationSignal;
import android.os.ParcelFileDescriptor;
import android.print.PageRange;
import android.print.PrintAttributes;
import android.print.PrintDocumentAdapter;
import android.print.PrintDocumentInfo;

import java.io.IOException;
import java.io.OutputStream;

final class PaymentPrintAdapter extends PrintDocumentAdapter {
    private final String name;
    private final byte[] pdf;

    PaymentPrintAdapter(String name, byte[] pdf) {
        this.name = name;
        this.pdf = pdf;
    }

    @Override
    public void onLayout(PrintAttributes previous, PrintAttributes current,
                         CancellationSignal cancellation, LayoutResultCallback callback,
                         Bundle extras) {
        if (cancellation.isCanceled()) {
            callback.onLayoutCancelled();
            return;
        }
        PrintDocumentInfo document = new PrintDocumentInfo.Builder(name)
                .setContentType(PrintDocumentInfo.CONTENT_TYPE_DOCUMENT)
                .setPageCount(PrintDocumentInfo.PAGE_COUNT_UNKNOWN)
                .build();
        callback.onLayoutFinished(document, !current.equals(previous));
    }

    @Override
    public void onWrite(PageRange[] pages, ParcelFileDescriptor destination,
                        CancellationSignal cancellation, WriteResultCallback callback) {
        new Thread(() -> {
            try (OutputStream output = new ParcelFileDescriptor.AutoCloseOutputStream(destination)) {
                for (int offset = 0; offset < pdf.length; offset += 8192) {
                    if (cancellation.isCanceled()) {
                        callback.onWriteCancelled();
                        return;
                    }
                    output.write(pdf, offset, Math.min(8192, pdf.length - offset));
                }
            } catch (IOException ex) {
                callback.onWriteFailed("Gagal menyiapkan PDF Payment.");
                return;
            }
            callback.onWriteFinished(new PageRange[]{PageRange.ALL_PAGES});
        }, "PaymentPrint").start();
    }
}
