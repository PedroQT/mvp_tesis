import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../models/publicacion.dart';
import '../../services/publicacion_service.dart';

class PublicacionFormView extends StatefulWidget {
  final String? id;

  const PublicacionFormView({super.key, this.id});

  @override
  State<PublicacionFormView> createState() => _PublicacionFormViewState();
}

class _PublicacionFormViewState extends State<PublicacionFormView> {
  final _formKey = GlobalKey<FormState>();
  final PublicacionService _publicacionService = PublicacionService();
  final TextEditingController _imagenUrlController = TextEditingController();
  final TextEditingController _piePaginaController = TextEditingController();

  bool _isLoading = false;
  int _likes = 0;
  String _visibilidad = 'publica';
  String? _usuarioId;

  @override
  void initState() {
    super.initState();
    _loadUsuarioId();
    _loadData();
  }

  Future<void> _loadUsuarioId() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _usuarioId = prefs.getString('uid'); // Usar 'uid' que es como se guarda en AuthService
    });
  }

  @override
  void dispose() {
    _imagenUrlController.dispose();
    _piePaginaController.dispose();
    super.dispose();
  }

  Future<void> _loadData() async {
    if (widget.id != null) {
      setState(() => _isLoading = true);
      final publicacion = await _publicacionService.getPublicacionById(widget.id!);
      if (publicacion != null && mounted) {
        setState(() {
          _imagenUrlController.text = publicacion.imagenUrl;
          _piePaginaController.text = publicacion.piePagina;
          _likes = publicacion.likes;
          _visibilidad = publicacion.visibilidad;
          _isLoading = false;
        });
      } else {
        setState(() => _isLoading = false);
      }
    }
  }

  Future<void> _savePublicacion() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    setState(() => _isLoading = true);

    try {
      final publicacion = Publicacion(
        id: widget.id ?? '',
        imagenUrl: _imagenUrlController.text.trim(),
        likes: _likes,
        piePagina: _piePaginaController.text.trim(),
        visibilidad: _visibilidad,
        usuarioId: _usuarioId ?? '', // Agregar el ID del usuario logueado
      );

      if (widget.id == null) {
        await _publicacionService.addPublicacion(publicacion);
      } else {
        await _publicacionService.updatePublicacion(widget.id!, publicacion);
      }

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.2),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Icon(
                    Icons.check_circle,
                    color: Colors.white,
                    size: 20,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    widget.id == null
                        ? 'Publicación creada exitosamente'
                        : 'Publicación actualizada exitosamente',
                    style: const TextStyle(fontWeight: FontWeight.w500),
                  ),
                ),
              ],
            ),
            backgroundColor: const Color(0xFF0047AB),
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            margin: const EdgeInsets.all(16),
          ),
        );
        context.pop();
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.2),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Icon(
                    Icons.error,
                    color: Colors.white,
                    size: 20,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    'Error: $e',
                    style: const TextStyle(fontWeight: FontWeight.w500),
                  ),
                ),
              ],
            ),
            backgroundColor: const Color(0xFFDC143C),
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            margin: const EdgeInsets.all(16),
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final isDesktop = size.width > 1200;

    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F0), // Blanco hueso
      appBar: AppBar(
        elevation: 0,
        backgroundColor: const Color(0xFF1A1A1A),
        foregroundColor: Colors.white,
        centerTitle: true,
        title: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    const Color(0xFFDC143C),
                    const Color(0xFF8B0000),
                  ],
                ),
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Icon(Icons.add_photo_alternate, size: 20),
            ),
            const SizedBox(width: 12),
            Text(
              widget.id == null ? 'Nueva Publicación' : 'Editar Publicación',
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 20,
              ),
            ),
          ],
        ),
      ),
      body: _isLoading
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          const Color(0xFFDC143C),
                          const Color(0xFF0047AB),
                        ],
                      ),
                      shape: BoxShape.circle,
                    ),
                    child: const CircularProgressIndicator(
                      color: Colors.white,
                      strokeWidth: 3,
                    ),
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    'Procesando...',
                    style: TextStyle(
                      color: Color(0xFF1A1A1A),
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            )
          : SingleChildScrollView(
              padding: EdgeInsets.all(isDesktop ? 32 : 16),
              child: Center(
                child: ConstrainedBox(
                  constraints: BoxConstraints(
                    maxWidth: isDesktop ? 800 : double.infinity,
                  ),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        // Vista previa de la imagen con estilo elegante
                        if (_imagenUrlController.text.isNotEmpty) ...[
                          Container(
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(20),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withValues(alpha: 0.08),
                                  blurRadius: 20,
                                  offset: const Offset(0, 4),
                                ),
                              ],
                            ),
                            clipBehavior: Clip.antiAlias,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Container(
                                  padding: const EdgeInsets.all(16),
                                  decoration: BoxDecoration(
                                    gradient: LinearGradient(
                                      colors: [
                                        const Color(0xFFDC143C).withValues(alpha: 0.1),
                                        const Color(0xFF0047AB).withValues(alpha: 0.1),
                                      ],
                                    ),
                                  ),
                                  child: Row(
                                    children: [
                                      Container(
                                        padding: const EdgeInsets.all(8),
                                        decoration: BoxDecoration(
                                          color: Colors.white,
                                          borderRadius: BorderRadius.circular(8),
                                        ),
                                        child: const Icon(
                                          Icons.preview,
                                          color: Color(0xFFDC143C),
                                          size: 20,
                                        ),
                                      ),
                                      const SizedBox(width: 12),
                                      const Text(
                                        'Vista Previa',
                                        style: TextStyle(
                                          fontWeight: FontWeight.bold,
                                          fontSize: 16,
                                          color: Color(0xFF1A1A1A),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                ClipRRect(
                                  borderRadius: const BorderRadius.vertical(
                                    bottom: Radius.circular(20),
                                  ),
                                  child: SizedBox(
                                    height: 400,
                                    width: double.infinity,
                                    child: Image.network(
                                      _imagenUrlController.text,
                                      fit: BoxFit.cover,
                                      errorBuilder: (context, error, stackTrace) {
                                        return Container(
                                          decoration: BoxDecoration(
                                            gradient: LinearGradient(
                                              colors: [
                                                const Color(0xFFDC143C).withValues(alpha: 0.2),
                                                const Color(0xFF0047AB).withValues(alpha: 0.2),
                                              ],
                                            ),
                                          ),
                                          child: const Center(
                                            child: Column(
                                              mainAxisAlignment: MainAxisAlignment.center,
                                              children: [
                                                Icon(
                                                  Icons.broken_image,
                                                  size: 64,
                                                  color: Color(0xFF1A1A1A),
                                                ),
                                                SizedBox(height: 8),
                                                Text(
                                                  'URL inválida',
                                                  style: TextStyle(
                                                    color: Color(0xFF1A1A1A),
                                                    fontWeight: FontWeight.w500,
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                        );
                                      },
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 24),
                        ],

                        // Información de la publicación
                        Container(
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(20),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withValues(alpha: 0.08),
                                blurRadius: 20,
                                offset: const Offset(0, 4),
                              ),
                            ],
                          ),
                          child: Padding(
                            padding: const EdgeInsets.all(24.0),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Container(
                                      padding: const EdgeInsets.all(10),
                                      decoration: BoxDecoration(
                                        gradient: LinearGradient(
                                          colors: [
                                            const Color(0xFFDC143C).withValues(alpha: 0.2),
                                            const Color(0xFF0047AB).withValues(alpha: 0.2),
                                          ],
                                        ),
                                        borderRadius: BorderRadius.circular(10),
                                      ),
                                      child: const Icon(
                                        Icons.edit_note,
                                        color: Color(0xFF1A1A1A),
                                        size: 24,
                                      ),
                                    ),
                                    const SizedBox(width: 12),
                                    const Text(
                                      'Información de la Publicación',
                                      style: TextStyle(
                                        fontSize: 18,
                                        fontWeight: FontWeight.bold,
                                        color: Color(0xFF1A1A1A),
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 24),

                                // URL de la imagen
                                TextFormField(
                                  controller: _imagenUrlController,
                                  style: const TextStyle(color: Color(0xFF1A1A1A)),
                                  decoration: InputDecoration(
                                    labelText: 'URL de la Imagen',
                                    hintText: 'https://ejemplo.com/imagen.jpg',
                                    hintStyle: TextStyle(color: Colors.grey.shade400),
                                    border: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(12),
                                      borderSide: BorderSide(color: Colors.grey.shade300),
                                    ),
                                    enabledBorder: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(12),
                                      borderSide: BorderSide(color: Colors.grey.shade300),
                                    ),
                                    focusedBorder: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(12),
                                      borderSide: const BorderSide(
                                        color: Color(0xFFDC143C),
                                        width: 2,
                                      ),
                                    ),
                                    errorBorder: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(12),
                                      borderSide: const BorderSide(
                                        color: Color(0xFFDC143C),
                                        width: 1.5,
                                      ),
                                    ),
                                    prefixIcon: Container(
                                      margin: const EdgeInsets.all(12),
                                      padding: const EdgeInsets.all(8),
                                      decoration: BoxDecoration(
                                        gradient: LinearGradient(
                                          colors: [
                                            const Color(0xFFDC143C).withValues(alpha: 0.2),
                                            const Color(0xFF0047AB).withValues(alpha: 0.2),
                                          ],
                                        ),
                                        borderRadius: BorderRadius.circular(8),
                                      ),
                                      child: const Icon(
                                        Icons.image,
                                        color: Color(0xFF1A1A1A),
                                        size: 20,
                                      ),
                                    ),
                                    filled: true,
                                    fillColor: const Color(0xFFF5F5F0),
                                  ),
                                  keyboardType: TextInputType.url,
                                  onChanged: (value) {
                                    setState(() {}); // Actualizar vista previa
                                  },
                                  validator: (value) {
                                    if (value == null || value.isEmpty) {
                                      return 'Por favor ingresa la URL de la imagen';
                                    }
                                    if (!value.startsWith('http://') &&
                                        !value.startsWith('https://')) {
                                      return 'La URL debe comenzar con http:// o https://';
                                    }
                                    return null;
                                  },
                                ),
                                const SizedBox(height: 20),

                                // Pie de página
                                TextFormField(
                                  controller: _piePaginaController,
                                  style: const TextStyle(color: Color(0xFF1A1A1A)),
                                  decoration: InputDecoration(
                                    labelText: 'Pie de Página',
                                    hintText: 'Descripción o mensaje',
                                    hintStyle: TextStyle(color: Colors.grey.shade400),
                                    border: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(12),
                                      borderSide: BorderSide(color: Colors.grey.shade300),
                                    ),
                                    enabledBorder: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(12),
                                      borderSide: BorderSide(color: Colors.grey.shade300),
                                    ),
                                    focusedBorder: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(12),
                                      borderSide: const BorderSide(
                                        color: Color(0xFFDC143C),
                                        width: 2,
                                      ),
                                    ),
                                    errorBorder: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(12),
                                      borderSide: const BorderSide(
                                        color: Color(0xFFDC143C),
                                        width: 1.5,
                                      ),
                                    ),
                                    prefixIcon: Container(
                                      margin: const EdgeInsets.all(12),
                                      padding: const EdgeInsets.all(8),
                                      decoration: BoxDecoration(
                                        gradient: LinearGradient(
                                          colors: [
                                            const Color(0xFFDC143C).withValues(alpha: 0.2),
                                            const Color(0xFF0047AB).withValues(alpha: 0.2),
                                          ],
                                        ),
                                        borderRadius: BorderRadius.circular(8),
                                      ),
                                      child: const Icon(
                                        Icons.text_fields,
                                        color: Color(0xFF1A1A1A),
                                        size: 20,
                                      ),
                                    ),
                                    filled: true,
                                    fillColor: const Color(0xFFF5F5F0),
                                  ),
                                  maxLines: 3,
                                  validator: (value) {
                                    if (value == null || value.isEmpty) {
                                      return 'Por favor ingresa el pie de página';
                                    }
                                    return null;
                                  },
                                ),
                                const SizedBox(height: 20),

                                // Likes
                                TextFormField(
                                  initialValue: _likes.toString(),
                                  style: const TextStyle(color: Color(0xFF1A1A1A)),
                                  decoration: InputDecoration(
                                    labelText: 'Likes',
                                    hintStyle: TextStyle(color: Colors.grey.shade400),
                                    border: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(12),
                                      borderSide: BorderSide(color: Colors.grey.shade300),
                                    ),
                                    enabledBorder: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(12),
                                      borderSide: BorderSide(color: Colors.grey.shade300),
                                    ),
                                    focusedBorder: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(12),
                                      borderSide: const BorderSide(
                                        color: Color(0xFFDC143C),
                                        width: 2,
                                      ),
                                    ),
                                    errorBorder: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(12),
                                      borderSide: const BorderSide(
                                        color: Color(0xFFDC143C),
                                        width: 1.5,
                                      ),
                                    ),
                                    prefixIcon: Container(
                                      margin: const EdgeInsets.all(12),
                                      padding: const EdgeInsets.all(8),
                                      decoration: BoxDecoration(
                                        gradient: LinearGradient(
                                          colors: [
                                            const Color(0xFFDC143C).withValues(alpha: 0.2),
                                            const Color(0xFF8B0000).withValues(alpha: 0.2),
                                          ],
                                        ),
                                        borderRadius: BorderRadius.circular(8),
                                      ),
                                      child: const Icon(
                                        Icons.favorite,
                                        color: Color(0xFFDC143C),
                                        size: 20,
                                      ),
                                    ),
                                    filled: true,
                                    fillColor: const Color(0xFFF5F5F0),
                                  ),
                                  keyboardType: TextInputType.number,
                                  onChanged: (value) {
                                    _likes = int.tryParse(value) ?? 0;
                                  },
                                  validator: (value) {
                                    if (value == null || value.isEmpty) {
                                      return 'Por favor ingresa el número de likes';
                                    }
                                    if (int.tryParse(value) == null) {
                                      return 'Por favor ingresa un número válido';
                                    }
                                    return null;
                                  },
                                ),
                                const SizedBox(height: 20),

                                // Visibilidad
                                DropdownButtonFormField<String>(
                                  initialValue: _visibilidad,
                                  style: const TextStyle(color: Color(0xFF1A1A1A)),
                                  decoration: InputDecoration(
                                    labelText: 'Visibilidad',
                                    border: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(12),
                                      borderSide: BorderSide(color: Colors.grey.shade300),
                                    ),
                                    enabledBorder: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(12),
                                      borderSide: BorderSide(color: Colors.grey.shade300),
                                    ),
                                    focusedBorder: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(12),
                                      borderSide: const BorderSide(
                                        color: Color(0xFFDC143C),
                                        width: 2,
                                      ),
                                    ),
                                    prefixIcon: Container(
                                      margin: const EdgeInsets.all(12),
                                      padding: const EdgeInsets.all(8),
                                      decoration: BoxDecoration(
                                        gradient: LinearGradient(
                                          colors: [
                                            const Color(0xFF0047AB).withValues(alpha: 0.2),
                                            const Color(0xFF0047AB).withValues(alpha: 0.1),
                                          ],
                                        ),
                                        borderRadius: BorderRadius.circular(8),
                                      ),
                                      child: const Icon(
                                        Icons.visibility,
                                        color: Color(0xFF0047AB),
                                        size: 20,
                                      ),
                                    ),
                                    filled: true,
                                    fillColor: const Color(0xFFF5F5F0),
                                  ),
                                  items: ['publica', 'privada']
                                      .map((vis) => DropdownMenuItem(
                                            value: vis,
                                            child: Row(
                                              children: [
                                                Icon(
                                                  vis == 'publica'
                                                      ? Icons.public
                                                      : Icons.lock,
                                                  size: 18,
                                                  color: vis == 'publica'
                                                      ? const Color(0xFF0047AB)
                                                      : Colors.grey.shade700,
                                                ),
                                                const SizedBox(width: 8),
                                                Text(
                                                  vis == 'publica' ? 'Pública' : 'Privada',
                                                ),
                                              ],
                                            ),
                                          ))
                                      .toList(),
                                  onChanged: (value) {
                                    setState(() => _visibilidad = value!);
                                  },
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(height: 32),

                        // Botones con estilo elegante
                        Row(
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [
                            OutlinedButton(
                              onPressed: () => context.pop(),
                              style: OutlinedButton.styleFrom(
                                foregroundColor: const Color(0xFF1A1A1A),
                                side: BorderSide(color: Colors.grey.shade300, width: 1.5),
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 32,
                                  vertical: 16,
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                              ),
                              child: const Text(
                                'Cancelar',
                                style: TextStyle(
                                  fontWeight: FontWeight.w600,
                                  fontSize: 15,
                                ),
                              ),
                            ),
                            const SizedBox(width: 16),
                            Container(
                              decoration: BoxDecoration(
                                gradient: LinearGradient(
                                  colors: [
                                    const Color(0xFFDC143C),
                                    const Color(0xFF8B0000),
                                  ],
                                ),
                                borderRadius: BorderRadius.circular(12),
                                boxShadow: [
                                  BoxShadow(
                                    color: const Color(0xFFDC143C).withValues(alpha: 0.3),
                                    blurRadius: 8,
                                    offset: const Offset(0, 4),
                                  ),
                                ],
                              ),
                              child: ElevatedButton(
                                onPressed: _isLoading ? null : _savePublicacion,
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: Colors.transparent,
                                  shadowColor: Colors.transparent,
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 32,
                                    vertical: 16,
                                  ),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(
                                      widget.id == null ? Icons.add : Icons.save,
                                      size: 20,
                                    ),
                                    const SizedBox(width: 8),
                                    Text(
                                      widget.id == null ? 'Crear' : 'Actualizar',
                                      style: const TextStyle(
                                        fontWeight: FontWeight.bold,
                                        fontSize: 15,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
    );
  }
}
