import 'package:flutter/material.dart';
import 'package:syncfusion_flutter_calendar/calendar.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

// Asegúrate de ajustar las rutas según tu proyecto
import 'package:anotate/models/evento_modelo.dart'; 
import 'package:anotate/screens/progreso_screen.dart'; 

class CalendarioScreen extends StatefulWidget {
  const CalendarioScreen({super.key});

  @override
  State<CalendarioScreen> createState() => _CalendarioScreenState();
}

class _CalendarioScreenState extends State<CalendarioScreen> {
  final CalendarController _calendarController = CalendarController();
  final _supabase = Supabase.instance.client;

  int _selectedIndex = 1; // 0 = Año, 1 = Mes
  DateTime _fechaActual = DateTime.now();
  
  List<Event> _eventos = [];

  @override
  void initState() {
    super.initState();
    _cargarEventosCalendario();
  }

  // ==========================================
  // OBTENER EVENTOS DE SUPABASE
  // ==========================================
  Future<void> _cargarEventosCalendario() async {
    try {
      final userId = _supabase.auth.currentUser?.id;
      if (userId == null) return;

      final response = await _supabase
          .from('eventos')
          .select()
          .eq('usuario_id', userId);

      final List<Event> listaTemporal = List<Map<String, dynamic>>.from(response)
          .map((json) => Event.fromJson(json))
          .toList();

      if (mounted) {
        setState(() {
          _eventos = listaTemporal;
        });
      }
    } catch (e) {
      debugPrint('Error al cargar eventos para el calendario: $e');
    }
  }

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
      if (index == 1) {
        _calendarController.view = CalendarView.month;
      }
    });
  }

  Widget _buildVistaAnual(ThemeData tema) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              IconButton(
                icon: Icon(Icons.chevron_left, color: tema.iconTheme.color),
                onPressed: () {
                  setState(() {
                    _fechaActual = DateTime(_fechaActual.year - 1, 1);
                  });
                },
              ),
              Text(
                '${_fechaActual.year}',
                style: TextStyle(
                  color: tema.textTheme.titleLarge?.color,
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
              IconButton(
                icon: Icon(Icons.chevron_right, color: tema.iconTheme.color),
                onPressed: () {
                  setState(() {
                    _fechaActual = DateTime(_fechaActual.year + 1, 1);
                  });
                },
              ),
            ],
          ),
        ),
        Expanded(
          child: GridView.builder(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 3,
              childAspectRatio: 0.85,
              crossAxisSpacing: 8,
              mainAxisSpacing: 8,
            ),
            itemCount: 12,
            itemBuilder: (context, index) {
              final mes = index + 1;
              return _MiniMes(
                year: _fechaActual.year,
                month: mes,
                hoy: DateTime.now(),
                onTap: () {
                  setState(() {
                    _selectedIndex = 1;
                    _fechaActual = DateTime(_fechaActual.year, mes);
                    _calendarController.view = CalendarView.month;
                    _calendarController.displayDate = DateTime(
                      _fechaActual.year,
                      mes,
                    );
                  });
                },
              );
            },
          ),
        ),
      ],
    );
  }

  String _tituloAppBar() {
    if (_selectedIndex == 0) {
      return '${_fechaActual.year}';
    }
    return '${_fechaActual.month} / ${_fechaActual.year}';
  }

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);

    return Scaffold(
      backgroundColor: tema.scaffoldBackgroundColor,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: Text(
          _tituloAppBar(),
          style: TextStyle(
            color: tema.colorScheme.onSurface,
            fontSize: 24,
            fontWeight: FontWeight.bold,
          ),
        ),
        iconTheme: IconThemeData(color: tema.colorScheme.onSurface),
        actions: [
          IconButton(
            icon: Icon(Icons.today, color: tema.colorScheme.primary),
            tooltip: 'Hoy',
            onPressed: () {
              setState(() {
                _fechaActual = DateTime.now();
                if (_selectedIndex != 0) {
                  _calendarController.displayDate = DateTime.now();
                }
              });
            },
          ),
        ],
      ),
      body: _selectedIndex == 0
          ? _buildVistaAnual(tema)
          : SfCalendar(
              controller: _calendarController,
              dataSource: EventosDataSource(_eventos), 
              onViewChanged: (ViewChangedDetails details) {
                if (details.visibleDates.isNotEmpty) {
                  final fecha = details.visibleDates[details.visibleDates.length ~/ 2];
                  WidgetsBinding.instance.addPostFrameCallback((_) {
                    if (mounted) {
                      setState(() {
                        _fechaActual = fecha;
                      });
                    }
                  });
                }
              },
              onTap: (CalendarTapDetails details) {
                if (details.targetElement == CalendarElement.calendarCell) {
                  final DateTime fechaSeleccionada = details.date!;
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => ProgresoScreen(
                        fechaSeleccionada: fechaSeleccionada,
                      ),
                    ),
                  ).then((_) {
                    _cargarEventosCalendario();
                  });
                }
              },
              view: CalendarView.month,
              initialDisplayDate: DateTime.now(),
              todayHighlightColor: tema.colorScheme.primary,
              backgroundColor: Colors.transparent,
              monthViewSettings: MonthViewSettings(
                showAgenda: false,
                appointmentDisplayMode: MonthAppointmentDisplayMode.indicator,
                monthCellStyle: MonthCellStyle(
                  textStyle: TextStyle(color: tema.colorScheme.onSurface),
                  trailingDatesTextStyle: TextStyle(color: tema.colorScheme.onSurface.withOpacity(0.5)),
                  leadingDatesTextStyle: TextStyle(color: tema.colorScheme.onSurface.withOpacity(0.5)),
                  backgroundColor: Colors.transparent,
                ),
              ),
              headerStyle: CalendarHeaderStyle(
                textStyle: TextStyle(
                  color: tema.colorScheme.onSurface,
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                ),
                backgroundColor: Colors.transparent,
              ),
              viewHeaderStyle: ViewHeaderStyle(
                dayTextStyle: TextStyle(color: tema.colorScheme.onSurface.withOpacity(0.6), fontSize: 12),
                dateTextStyle: TextStyle(color: tema.colorScheme.onSurface, fontSize: 13),
                backgroundColor: Colors.transparent,
              ),
              cellBorderColor: tema.dividerColor.withOpacity(0.1),
              selectionDecoration: BoxDecoration(
                color: tema.colorScheme.primary.withOpacity(0.2),
                shape: BoxShape.circle,
                border: Border.all(color: tema.colorScheme.primary, width: 1.5),
              ),
            ),
      bottomNavigationBar: BottomNavigationBar(
        backgroundColor: tema.colorScheme.surface,
        selectedItemColor: tema.colorScheme.primary,
        unselectedItemColor: tema.unselectedWidgetColor,
        currentIndex: _selectedIndex,
        type: BottomNavigationBarType.fixed,
        selectedLabelStyle: const TextStyle(fontSize: 12),
        unselectedLabelStyle: const TextStyle(fontSize: 12),
        onTap: _onItemTapped,
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.grid_4x4), label: 'Año'),
          BottomNavigationBarItem(icon: Icon(Icons.calendar_view_month), label: 'Mes'),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _calendarController.dispose();
    super.dispose();
  }
}

// ==========================================
// DATA SOURCE PARA SYNCFUSION CALENDAR
// ==========================================
class EventosDataSource extends CalendarDataSource {
  EventosDataSource(List<Event> source) {
    appointments = source;
  }

  @override
  DateTime getStartTime(int index) {
    return appointments![index].fechaInicio ?? DateTime.now();
  }

  // ─── EVITAMOS EL BLOQUE INFINITO ───
  @override
  DateTime getEndTime(int index) {
    final inicio = getStartTime(index);
    final finOriginal = appointments![index].fechaFin;
    final evento = appointments![index];

    if (finOriginal == null) {
      return inicio.add(const Duration(hours: 1));
    }

    // Si tiene repetición o abarca muchos días, acortamos la duración base de este "molde"
    // a 1 hora. La regla de repetición se encargará de clonarlo en los días correctos.
    bool tieneRepeticion = evento.repetir != null && evento.repetir!.isNotEmpty;
    
    if (tieneRepeticion || finOriginal.difference(inicio).inDays >= 1) {
      return inicio.add(const Duration(hours: 1)); 
    }

    return finOriginal;
  }

  @override
  String getSubject(int index) {
    return appointments![index].tittle ?? 'Sin título';
  }

  @override
  Color getColor(int index) {
    final String? hexColor = appointments![index].color;
    if (hexColor == null || !hexColor.startsWith('#')) {
      return const Color(0xFF8C9EFF);
    }
    return Color(int.parse(hexColor.replaceFirst('#', '0xFF')));
  }

  @override
  bool isAllDay(int index) {
    return false; 
  }

  // ─── 🚀 MAGIA DE REPETICIÓN APLICADA (A PRUEBA DE ACENTOS) ───
  @override
  String? getRecurrenceRule(int index) {
    final evento = appointments![index];
    
    // 1. Si no hay array de repetición, no se repite
    if (evento.repetir == null || evento.repetir!.isEmpty) {
      return null; 
    }

    // 2. Mapeo ultra-robusto (funciona si mandas 'Lunes', '1', 'MO', 'miércoles', 'MIÉ')
    List<String> diasFormateados = [];
    for (var dia in evento.repetir!) {
      // Limpiamos los textos: mayúsculas, sin espacios, y eliminamos tildes
      String diaStr = dia.toString().trim().toUpperCase();
      diaStr = diaStr
          .replaceAll('Á', 'A')
          .replaceAll('É', 'E')
          .replaceAll('Í', 'I')
          .replaceAll('Ó', 'O')
          .replaceAll('Ú', 'U');
      
      if (diaStr.startsWith('LUN') || diaStr == '1' || diaStr == 'MO') diasFormateados.add('MO');
      if (diaStr.startsWith('MAR') || diaStr == '2' || diaStr == 'TU') diasFormateados.add('TU');
      if (diaStr.startsWith('MIE') || diaStr == '3' || diaStr == 'WE') diasFormateados.add('WE');
      if (diaStr.startsWith('JUE') || diaStr == '4' || diaStr == 'TH') diasFormateados.add('TH');
      if (diaStr.startsWith('VIE') || diaStr == '5' || diaStr == 'FR') diasFormateados.add('FR');
      if (diaStr.startsWith('SAB') || diaStr == '6' || diaStr == 'SA') diasFormateados.add('SA');
      if (diaStr.startsWith('DOM') || diaStr == '7' || diaStr == 'SU') diasFormateados.add('SU');
    }

    // Si por alguna razón el mapeo falló, no repetimos
    if (diasFormateados.isEmpty) return null;

    String diasUnidos = diasFormateados.join(',');

    // 3. Regla con fecha límite (UNTIL) en formato exacto AAAAMMDDTHHMMSSZ
    if (evento.fechaFin != null) {
      final fin = evento.fechaFin!.toUtc();
      String hastaFecha = '${fin.year}'
          '${fin.month.toString().padLeft(2, '0')}'
          '${fin.day.toString().padLeft(2, '0')}T'
          '${fin.hour.toString().padLeft(2, '0')}'
          '${fin.minute.toString().padLeft(2, '0')}'
          '${fin.second.toString().padLeft(2, '0')}Z';

      return 'FREQ=WEEKLY;BYDAY=$diasUnidos;UNTIL=$hastaFecha';
    }

    // 4. Regla infinita si no hay fechaFin
    return 'FREQ=WEEKLY;BYDAY=$diasUnidos';
  }
}

// ─── Widget: Mini calendario de un mes para la vista anual ───────────────────
class _MiniMes extends StatelessWidget {
  final int year;
  final int month;
  final DateTime hoy;
  final VoidCallback onTap;

  const _MiniMes({
    required this.year,
    required this.month,
    required this.hoy,
    required this.onTap,
  });

  static const List<String> _nombresMes = [
    'Enero', 'Febrero', 'Marzo', 'Abril', 'Mayo', 'Junio',
    'Julio', 'Agosto', 'Septiembre', 'Octubre', 'Noviembre', 'Diciembre',
  ];

  static const List<String> _diasSemana = ['L', 'M', 'X', 'J', 'V', 'S', 'D'];

  @override
  Widget build(BuildContext context) {
    final tema = Theme.of(context);
    final esHoy = hoy.year == year && hoy.month == month;

    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: tema.cardColor,
          borderRadius: BorderRadius.circular(12),
          border: esHoy
              ? Border.all(color: tema.colorScheme.primary, width: 1.5)
              : Border.all(color: tema.dividerColor.withOpacity(0.1)),
        ),
        padding: const EdgeInsets.all(6),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Text(
              _nombresMes[month - 1],
              style: TextStyle(
                color: esHoy ? tema.colorScheme.primary : tema.colorScheme.onSurface,
                fontSize: 11,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 4),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: _diasSemana
                  .map(
                    (d) => Expanded(
                      child: Center(
                        child: Text(
                          d,
                          style: TextStyle(
                            color: tema.colorScheme.onSurface.withOpacity(0.5),
                            fontSize: 7,
                          ),
                        ),
                      ),
                    ),
                  )
                  .toList(),
            ),
            const SizedBox(height: 2),
            Expanded(child: _buildGridDias(tema)),
          ],
        ),
      ),
    );
  }

  Widget _buildGridDias(ThemeData tema) {
    final primerDia = DateTime(year, month, 1);
    final offset = primerDia.weekday - 1;
    final diasEnMes = DateUtils.getDaysInMonth(year, month);
    final totalCeldas = offset + diasEnMes;

    return GridView.builder(
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 7,
        childAspectRatio: 1,
      ),
      itemCount: totalCeldas,
      itemBuilder: (context, i) {
        if (i < offset) return const SizedBox();

        final dia = i - offset + 1;
        final esHoyDia = hoy.year == year && hoy.month == month && hoy.day == dia;

        return Center(
          child: Container(
            width: 14,
            height: 14,
            decoration: esHoyDia
                ? BoxDecoration(
                    color: tema.colorScheme.primary,
                    shape: BoxShape.circle,
                  )
                : null,
            child: Center(
              child: Text(
                '$dia',
                style: TextStyle(
                  color: esHoyDia 
                      ? tema.colorScheme.onPrimary 
                      : tema.colorScheme.onSurface.withOpacity(0.8),
                  fontSize: 7,
                  fontWeight: esHoyDia ? FontWeight.bold : FontWeight.normal,
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}