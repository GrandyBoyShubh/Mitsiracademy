package com.example.util

import android.content.Context
import android.content.Intent
import android.graphics.Bitmap
import android.graphics.BitmapFactory
import android.net.Uri
import android.provider.OpenableColumns
import android.util.Base64
import androidx.core.content.FileProvider
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.withContext
import java.io.ByteArrayOutputStream
import java.io.File
import kotlin.math.max
import kotlin.math.roundToInt

data class PreparedUploadFile(
    val fileName: String,
    val mimeType: String,
    val sizeBytes: Long,
    val chunks: List<String>
)

object MediaFileHelper {
    // Keep each Base64 chunk well under Firestore's 1 MiB document size limit
    const val CHUNK_CHAR_SIZE = 500_000
    const val MAX_FILE_BYTES = 2_000_000L // ~2 MB cap for embedded Firestore storage
    const val MAX_CHUNKS = 8

    suspend fun prepareImageFromUri(context: Context, uri: Uri): Result<PreparedUploadFile> =
        withContext(Dispatchers.IO) {
            try {
                val contentResolver = context.contentResolver
                val rawBytes = contentResolver.openInputStream(uri)?.use { it.readBytes() }
                    ?: return@withContext Result.failure(IllegalArgumentException("Unable to read selected image."))

                val bounds = BitmapFactory.Options().apply { inJustDecodeBounds = true }
                BitmapFactory.decodeByteArray(rawBytes, 0, rawBytes.size, bounds)
                val maxDim = max(bounds.outWidth, bounds.outHeight)
                val sampleSize = if (maxDim > 1400) {
                    (maxDim / 1400.0).roundToInt().coerceAtLeast(1)
                } else 1

                val decodeOpts = BitmapFactory.Options().apply { inSampleSize = sampleSize }
                val bitmap = BitmapFactory.decodeByteArray(rawBytes, 0, rawBytes.size, decodeOpts)
                    ?: return@withContext Result.failure(IllegalArgumentException("Could not decode image."))

                val scaled = scaleDownIfNeeded(bitmap, 1280)
                var quality = 78
                var jpegBytes: ByteArray
                do {
                    val out = ByteArrayOutputStream()
                    scaled.compress(Bitmap.CompressFormat.JPEG, quality, out)
                    jpegBytes = out.toByteArray()
                    quality -= 12
                } while (jpegBytes.size > MAX_FILE_BYTES && quality >= 30)

                if (scaled != bitmap) scaled.recycle()
                bitmap.recycle()

                if (jpegBytes.size > MAX_FILE_BYTES) {
                    return@withContext Result.failure(
                        IllegalArgumentException("Image is too large even after compression. Please choose a smaller photo.")
                    )
                }

                val name = resolveDisplayName(context, uri, "worksheet.jpg").let {
                    if (it.endsWith(".jpg", true) || it.endsWith(".jpeg", true)) it
                    else "${it.substringBeforeLast('.')}.jpg"
                }
                val chunks = encodeToChunks(jpegBytes)
                Result.success(
                    PreparedUploadFile(
                        fileName = name.take(140),
                        mimeType = "image/jpeg",
                        sizeBytes = jpegBytes.size.toLong(),
                        chunks = chunks
                    )
                )
            } catch (e: Exception) {
                Result.failure(e)
            }
        }

    suspend fun preparePdfFromUri(context: Context, uri: Uri): Result<PreparedUploadFile> =
        withContext(Dispatchers.IO) {
            try {
                val resolver = context.contentResolver
                val mime = resolver.getType(uri) ?: ""
                val displayName = resolveDisplayName(context, uri, "homework.pdf")
                val looksPdf = mime == "application/pdf" || displayName.endsWith(".pdf", ignoreCase = true)
                if (!looksPdf) {
                    return@withContext Result.failure(
                        IllegalArgumentException("Please select a valid PDF file (.pdf).")
                    )
                }

                val bytes = resolver.openInputStream(uri)?.use { it.readBytes() }
                    ?: return@withContext Result.failure(IllegalArgumentException("Unable to read selected PDF."))

                if (bytes.isEmpty()) {
                    return@withContext Result.failure(IllegalArgumentException("Selected PDF file is empty."))
                }
                if (bytes.size > MAX_FILE_BYTES) {
                    return@withContext Result.failure(
                        IllegalArgumentException(
                            "PDF exceeds 2 MB limit for direct upload. Please compress it or paste a Drive link below."
                        )
                    )
                }

                val chunks = encodeToChunks(bytes)
                if (chunks.size > MAX_CHUNKS) {
                    return@withContext Result.failure(IllegalArgumentException("PDF exceeds maximum chunk capacity."))
                }

                val safeName = if (displayName.endsWith(".pdf", ignoreCase = true)) displayName else "$displayName.pdf"
                Result.success(
                    PreparedUploadFile(
                        fileName = safeName.take(140),
                        mimeType = "application/pdf",
                        sizeBytes = bytes.size.toLong(),
                        chunks = chunks
                    )
                )
            } catch (e: Exception) {
                Result.failure(e)
            }
        }

    fun decodeChunksToBytes(chunks: List<String>): ByteArray {
        val combined = chunks.joinToString(separator = "")
        return Base64.decode(combined, Base64.DEFAULT)
    }

    fun decodeImageBitmap(bytes: ByteArray): Bitmap? =
        try {
            BitmapFactory.decodeByteArray(bytes, 0, bytes.size)
        } catch (_: Exception) {
            null
        }

    fun openBytesWithSystemViewer(
        context: Context,
        bytes: ByteArray,
        fileName: String,
        mimeType: String
    ): Result<Unit> {
        return try {
            val cacheDir = File(context.cacheDir, "homework").apply { mkdirs() }
            val safeFileName = fileName.replace(Regex("[^a-zA-Z0-9._\\-]"), "_")
            val file = File(cacheDir, safeFileName)
            file.writeBytes(bytes)

            val uri = FileProvider.getUriForFile(
                context,
                "${context.packageName}.fileprovider",
                file
            )
            val intent = Intent(Intent.ACTION_VIEW).apply {
                setDataAndType(uri, mimeType)
                addFlags(Intent.FLAG_GRANT_READ_URI_PERMISSION)
                addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
            }
            context.startActivity(Intent.createChooser(intent, "Open $fileName").apply {
                addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
            })
            Result.success(Unit)
        } catch (e: Exception) {
            Result.failure(e)
        }
    }

    private fun encodeToChunks(bytes: ByteArray): List<String> {
        val encoded = Base64.encodeToString(bytes, Base64.NO_WRAP)
        val chunks = mutableListOf<String>()
        var index = 0
        while (index < encoded.length) {
            val end = (index + CHUNK_CHAR_SIZE).coerceAtMost(encoded.length)
            chunks.add(encoded.substring(index, end))
            index = end
        }
        return chunks
    }

    private fun scaleDownIfNeeded(bitmap: Bitmap, maxEdge: Int): Bitmap {
        val maxCurrent = max(bitmap.width, bitmap.height)
        if (maxCurrent <= maxEdge) return bitmap
        val ratio = maxEdge.toFloat() / maxCurrent.toFloat()
        val newW = (bitmap.width * ratio).roundToInt().coerceAtLeast(1)
        val newH = (bitmap.height * ratio).roundToInt().coerceAtLeast(1)
        return Bitmap.createScaledBitmap(bitmap, newW, newH, true)
    }

    private fun resolveDisplayName(context: Context, uri: Uri, fallback: String): String {
        return try {
            context.contentResolver.query(uri, null, null, null, null)?.use { cursor ->
                val nameIndex = cursor.getColumnIndex(OpenableColumns.DISPLAY_NAME)
                if (cursor.moveToFirst() && nameIndex >= 0) {
                    cursor.getString(nameIndex)?.takeIf { it.isNotBlank() } ?: fallback
                } else fallback
            } ?: fallback
        } catch (_: Exception) {
            fallback
        }
    }
}
