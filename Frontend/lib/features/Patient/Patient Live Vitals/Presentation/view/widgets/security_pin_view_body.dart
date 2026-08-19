import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:medi_cloud_app/constant.dart';
import 'package:medi_cloud_app/features/Patient/Patient%20Live%20Vitals/Presentation/view_model/security_pin_cubit.dart';

class SecurityPinViewBody extends StatelessWidget {
  const SecurityPinViewBody({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<SecurityPinCubit, SecurityPinState>(
      builder: (context, state) {
        if (state is SecurityPinLoading || state is SecurityPinInitial) {
          return const Center(child: CircularProgressIndicator(color: kPrimaryColor));
        } else if (state is SecurityPinError) {
          return Center(
            child: Text(
              state.message,
              style: const TextStyle(color: Colors.red, fontSize: 16),
            ),
          );
        } else if (state is SecurityPinSuccess) {
          final formattedPin = state.pin.split('').join(' ');
          
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Text(
                  'Your Security PIN is',
                  style: TextStyle(fontSize: 18, color: kShadePrimaryColor, fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 24),
                
                Text(
                  formattedPin, 
                  style: const TextStyle(fontSize: 28, fontWeight: FontWeight.w900, letterSpacing: 2, color: kDarkTextColor),
                ),
                const SizedBox(height: 40),
                
                SizedBox(
                  width: 160,
                  height: 50,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: kPrimaryColor,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(25)),
                      elevation: 0,
                    ),
                    onPressed: () {
                      Clipboard.setData(ClipboardData(text: state.pin)).then((_) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('PIN copied to clipboard!')),
                        );
                      });
                    },
                    child: const Text(
                      'Copy',
                      style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold),
                    ),
                  ),
                ),
              ],
            ),
          );
        }
        return const SizedBox.shrink();
      },
    );
  }
}